import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

class PriceTick extends Equatable {
  const PriceTick({
    required this.code,
    this.exchange,
    this.tradingDate,
    required this.close,
    this.reference,
    this.change,
    this.changePct,
    this.volume = 0,
    this.tradedValue,
    this.emittedAt,
    this.ceiling,
    this.floor,
  });

  final String code;
  final String? exchange;
  final String? tradingDate;
  final double close;
  final double? reference;
  final double? change;
  final double? changePct;
  final int volume;
  final double? tradedValue;
  final DateTime? emittedAt;
  final double? ceiling;
  final double? floor;

  factory PriceTick.fromJson(Map<String, dynamic> json) {
    return PriceTick(
      code: (json['code']?.toString() ?? '').toUpperCase(),
      exchange: json['exchange']?.toString(),
      tradingDate: json['tradingDate']?.toString(),
      close: (json['close'] as num?)?.toDouble() ?? 0,
      reference: (json['reference'] as num?)?.toDouble(),
      change: (json['change'] as num?)?.toDouble(),
      changePct: (json['changePct'] as num?)?.toDouble(),
      volume: (json['volume'] as num?)?.toInt() ?? 0,
      tradedValue: (json['tradedValue'] as num?)?.toDouble(),
      emittedAt: json['emittedAt'] is String
          ? DateTime.tryParse(json['emittedAt'] as String)
          : null,
      ceiling: (json['ceiling'] as num?)?.toDouble(),
      floor: (json['floor'] as num?)?.toDouble(),
    );
  }

  @override
  List<Object?> get props => [
    code,
    exchange,
    tradingDate,
    close,
    reference,
    change,
    changePct,
    volume,
    tradedValue,
    emittedAt,
    ceiling,
    floor,
  ];
}

/// Số liệu tổng hợp máy chủ tự đẩy trong phiên, vd. hiệu suất ngành.
typedef TopicUpdate = ({String topic, Map<String, dynamic> data});

typedef WsChannelFactory = WebSocketChannel Function(Uri uri);

/// Singleton multiplexed WebSocket hub with reference-counted subscriptions.
class MarketWsHub {
  MarketWsHub({required this.wsUrl, WsChannelFactory? channelFactory})
    : _channelFactory = channelFactory ?? WebSocketChannel.connect;

  final String wsUrl;
  final WsChannelFactory _channelFactory;

  final Map<String, int> _refCounts = {};
  final Set<String> _topics = {};
  final Map<String, PriceTick> _latestTicks = {};
  final StreamController<PriceTick> _tickController =
      StreamController<PriceTick>.broadcast();
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  final StreamController<TopicUpdate> _topicController =
      StreamController<TopicUpdate>.broadcast();
  final StreamController<bool> _sessionController =
      StreamController<bool>.broadcast();

  WebSocketChannel? _channel;
  bool _marketOpen = false;
  StreamSubscription<dynamic>? _subscription;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _disposed = false;
  bool _connected = false;

  static const _maxPerMessage = 100;
  static const _backoffSeconds = [1, 2, 4, 8, 15];

  bool get isConnected => _connected;
  Stream<bool> get connectionStream => _connectionController.stream;

  /// Sàn đang trong phiên, theo máy chủ. Chưa biết hoặc mất kết nối thì là `false`.
  bool get isMarketOpen => _marketOpen;
  Stream<bool> get sessionStream => _sessionController.stream;
  Stream<TopicUpdate> get topicStream => _topicController.stream;
  Stream<PriceTick> get tickStream => _tickController.stream;
  Map<String, PriceTick> get latestTicks => Map.unmodifiable(_latestTicks);

  void subscribe(Iterable<String> codes) {
    final added = <String>[];
    for (final raw in codes) {
      final code = raw.trim().toUpperCase();
      if (code.isEmpty) continue;
      final prev = _refCounts[code] ?? 0;
      _refCounts[code] = prev + 1;
      if (prev == 0) {
        added.add(code);
      } else if (_latestTicks[code] case final tick?) {
        // Máy chủ chỉ gửi giá hiện tại ở lần đăng ký đầu. Màn hình mở sau phải
        // được phát lại, không thì hiện giá phiên trước tới lệnh khớp kế tiếp.
        scheduleMicrotask(() => _emitTick(tick));
      }
    }
    if (added.isEmpty) return;
    final wasDisconnected = _channel == null;
    _ensureConnected();
    if (!wasDisconnected) {
      _sendSubscribe(added);
    }
  }

  void unsubscribe(Iterable<String> codes) {
    final removed = <String>[];
    for (final raw in codes) {
      final code = raw.trim().toUpperCase();
      if (code.isEmpty) continue;
      final prev = _refCounts[code] ?? 0;
      if (prev <= 1) {
        if (_refCounts.remove(code) != null) removed.add(code);
      } else {
        _refCounts[code] = prev - 1;
      }
    }
    if (removed.isNotEmpty) {
      _send({'action': 'unsubscribe', 'symbols': removed});
    }
  }

  /// Thay toàn bộ các chủ đề đang theo dõi.
  void followTopics(Set<String> topics) {
    final added = topics.difference(_topics).toList();
    final removed = _topics.difference(topics).toList();
    _topics
      ..clear()
      ..addAll(topics);
    if (removed.isNotEmpty) {
      _send({'action': 'unsubscribe', 'topics': removed});
    }
    if (added.isEmpty) return;
    if (_channel == null) {
      _ensureConnected();
    } else {
      _send({'action': 'subscribe', 'topics': added});
    }
  }

  void _ensureConnected() {
    if (_disposed || _channel != null) return;
    try {
      final channel = _channelFactory(Uri.parse(wsUrl));
      _channel = channel;
      // Chỉ coi là đã nối khi bắt tay xong; nếu không, đèn báo sẽ sai và
      // thời gian chờ nối lại không bao giờ tăng.
      channel.ready
          .then((_) {
            if (_disposed || !identical(_channel, channel)) return;
            _connected = true;
            _reconnectAttempt = 0;
            _connectionController.add(true);
          })
          .catchError((Object error) {
            debugPrint('MarketWsHub connect failed: $error');
          });

      _subscription = channel.stream.listen(
        _onMessage,
        onError: (Object error) {
          debugPrint('MarketWsHub error: $error');
          _handleDisconnect();
        },
        onDone: _handleDisconnect,
        cancelOnError: true,
      );

      _pingTimer?.cancel();
      _pingTimer = Timer.periodic(const Duration(seconds: 25), (_) {
        _send({'action': 'ping'});
      });

      if (_refCounts.isNotEmpty) {
        _sendSubscribe(_refCounts.keys.toList());
      }
      if (_topics.isNotEmpty) {
        _send({'action': 'subscribe', 'topics': _topics.toList()});
      }
    } catch (e) {
      debugPrint('MarketWsHub connect failed: $e');
      _handleDisconnect();
    }
  }

  void _onMessage(dynamic raw) {
    if (raw is! String) return;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return;
      final type = map['type'];
      if (type == 'session') {
        _setMarketOpen(map['open'] == true);
      } else if (type == 'snapshot' && map['items'] is List) {
        for (final entry in map['items'] as List) {
          if (entry is Map) {
            _emitTick(PriceTick.fromJson(Map<String, dynamic>.from(entry)));
          }
        }
      } else if (type == 'topic' && map['data'] is Map) {
        _topicController.add((
          topic: map['topic'].toString(),
          data: Map<String, dynamic>.from(map['data'] as Map),
        ));
      } else if (type == 'tick' && map['item'] is Map) {
        _emitTick(
          PriceTick.fromJson(Map<String, dynamic>.from(map['item'] as Map)),
        );
      }
    } catch (e) {
      debugPrint('MarketWsHub decode error: $e');
    }
  }

  void _setMarketOpen(bool open) {
    if (_marketOpen == open) return;
    _marketOpen = open;
    if (!_sessionController.isClosed) _sessionController.add(open);
  }

  void _emitTick(PriceTick tick) {
    if (tick.code.isEmpty) return;
    _latestTicks[tick.code] = tick;
    if (!_tickController.isClosed) {
      _tickController.add(tick);
    }
  }

  /// Máy chủ chỉ nhận tối đa [_maxPerMessage] mã mỗi lệnh, phần dư bị bỏ qua.
  void _sendSubscribe(List<String> codes) {
    for (var i = 0; i < codes.length; i += _maxPerMessage) {
      _send({
        'action': 'subscribe',
        'symbols': codes.skip(i).take(_maxPerMessage).toList(),
      });
    }
  }

  void _send(Map<String, dynamic> payload) {
    final channel = _channel;
    if (channel == null) return;
    try {
      channel.sink.add(jsonEncode(payload));
    } catch (e) {
      debugPrint('MarketWsHub send error: $e');
    }
  }

  void _handleDisconnect() {
    _pingTimer?.cancel();
    _subscription?.cancel();
    _subscription = null;
    _channel = null;
    _setMarketOpen(false);
    if (_connected) {
      _connected = false;
      if (!_connectionController.isClosed) _connectionController.add(false);
    }
    if (_disposed || (_refCounts.isEmpty && _topics.isEmpty)) return;

    final delaySec =
        _backoffSeconds[_reconnectAttempt < _backoffSeconds.length
            ? _reconnectAttempt
            : _backoffSeconds.length - 1];
    _reconnectAttempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: delaySec), _ensureConnected);
  }

  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _pingTimer?.cancel();
    _subscription?.cancel();
    _channel?.sink.close();
    _tickController.close();
    _topicController.close();
    _connectionController.close();
    _sessionController.close();
  }
}
