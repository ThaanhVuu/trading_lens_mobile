import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';

class ServiceStatus {
  const ServiceStatus({required this.name, required this.up, this.memoryBytes});

  final String name;
  final bool up;
  final int? memoryBytes;
}

class SystemStatus {
  const SystemStatus({
    this.cpuPercent,
    this.memoryUsed,
    this.memoryTotal,
    this.diskUsed,
    this.diskTotal,
    this.uptime,
    this.services = const [],
  });

  final double? cpuPercent;
  final int? memoryUsed;
  final int? memoryTotal;
  final int? diskUsed;
  final int? diskTotal;
  final Duration? uptime;
  final List<ServiceStatus> services;

  factory SystemStatus.fromJson(Map<String, dynamic> json) {
    final host = Map<String, dynamic>.from(json['host'] as Map? ?? const {});
    int? integer(String key) => (host[key] as num?)?.toInt();
    final uptime = integer('uptimeSeconds');
    return SystemStatus(
      cpuPercent: (host['cpuPercent'] as num?)?.toDouble(),
      memoryUsed: integer('memoryUsedBytes'),
      memoryTotal: integer('memoryTotalBytes'),
      diskUsed: integer('diskUsedBytes'),
      diskTotal: integer('diskTotalBytes'),
      uptime: uptime == null ? null : Duration(seconds: uptime),
      services: [
        for (final s
            in (json['services'] as List? ?? const []).whereType<Map>())
          ServiceStatus(
            name: s['name']?.toString() ?? '',
            up: s['up'] == true,
            memoryBytes: (s['memoryBytes'] as num?)?.toInt(),
          ),
      ],
    );
  }
}

class SystemRepository {
  SystemRepository(this._dio);

  final Dio _dio;

  Future<SystemStatus> fetch() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(ApiEndpoints.system);
      return SystemStatus.fromJson(res.data ?? const {});
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

/// CPU, RAM, ổ đĩa và các service; tự tải lại mỗi 10 giây khi đang hiển thị.
class SystemMonitorCard extends StatefulWidget {
  const SystemMonitorCard({super.key, required this.repository});

  static const interval = Duration(seconds: 10);

  final SystemRepository repository;

  @override
  State<SystemMonitorCard> createState() => _SystemMonitorCardState();
}

class _SystemMonitorCardState extends State<SystemMonitorCard> {
  Timer? _timer;
  SystemStatus? _status;
  String? _errorKey;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(SystemMonitorCard.interval, (_) {
      // Tab ẩn hoặc bị màn khác che thì không gọi máy chủ.
      if (TickerMode.valuesOf(context).enabled) _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    try {
      final status = await widget.repository.fetch();
      if (!mounted) return;
      setState(() {
        _status = status;
        _errorKey = null;
      });
    } on ApiException catch (e) {
      // Số cũ không còn đáng tin, thay bằng lỗi.
      if (!mounted) return;
      setState(() {
        _status = null;
        _errorKey = e.l10nKey;
      });
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = AppLocalizations.of(context);
    final status = _status;
    final secondary = AppTextStyles.caption.copyWith(
      color: palette.textSecondary,
    );
    final uptime = status?.uptime;

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.adminSystemTitle,
            style: AppTextStyles.headline.copyWith(
              color: palette.textPrimary,
              fontSize: 15,
            ),
          ),
          if (uptime != null)
            Text(
              l10n.adminSystemUptime(uptime.inDays, uptime.inHours % 24),
              style: secondary,
            ),
          const SizedBox(height: AppSpacing.sm),
          if (_errorKey != null)
            Text(l10n.apiError(_errorKey!), style: secondary)
          else if (status == null)
            const CupertinoActivityIndicator()
          else ...[
            _Gauge(
              label: 'CPU',
              ratio: status.cpuPercent == null
                  ? null
                  : status.cpuPercent! / 100,
            ),
            _Gauge(
              label: 'RAM',
              ratio: _ratio(status.memoryUsed, status.memoryTotal),
              detail: _usage(status.memoryUsed, status.memoryTotal),
            ),
            _Gauge(
              label: l10n.adminSystemDisk,
              ratio: _ratio(status.diskUsed, status.diskTotal),
              detail: _usage(status.diskUsed, status.diskTotal),
            ),
            for (final s in status.services)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.name,
                        style: AppTextStyles.label.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                    if (s.memoryBytes != null) ...[
                      Text(_size(s.memoryBytes!), style: secondary),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    StatusBadge(
                      label: s.up ? 'Đang chạy' : 'Đã tắt',
                      tone: s.up ? StatusTone.success : StatusTone.danger,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

double? _ratio(int? used, int? total) =>
    used == null || total == null || total <= 0 ? null : used / total;

String? _usage(int? used, int? total) =>
    used == null || total == null ? null : '${_size(used)} / ${_size(total)}';

String _size(int bytes) {
  const gb = 1024 * 1024 * 1024;
  return bytes >= gb
      ? '${(bytes / gb).toStringAsFixed(1)} GB'
      : '${(bytes / (1024 * 1024)).round()} MB';
}

/// Thanh phần trăm: vàng từ 80%, đỏ từ 90%.
class _Gauge extends StatelessWidget {
  const _Gauge({required this.label, required this.ratio, this.detail});

  final String label;
  final double? ratio;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final value = ratio?.clamp(0.0, 1.0);
    final color = switch (value ?? 0) {
      >= 0.9 => palette.danger,
      >= 0.8 => palette.statusWarning,
      _ => palette.statusSuccess,
    };
    final text = [
      ?detail,
      value == null ? '—' : '${(value * 100).round()}%',
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
              Text(text, style: AppTextStyles.caption.copyWith(color: color)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: ColoredBox(
              color: palette.outline,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value ?? 0,
                child: ColoredBox(
                  color: color,
                  child: const SizedBox(height: 6),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
