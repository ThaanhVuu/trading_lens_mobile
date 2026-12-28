import 'dart:async';

import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/loading_overlay.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/feature/personal/device_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key, required this.repository, this.changes});

  final DeviceRepository repository;

  /// Có tín hiệu là danh sách trên máy chủ vừa đổi, ví dụ máy khác đăng nhập.
  final Stream<void>? changes;

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  List<LoginDevice>? _devices;
  bool _loading = true;
  String? _error;
  int _request = 0;
  StreamSubscription<void>? _changes;

  @override
  void initState() {
    super.initState();
    _load();
    _changes = widget.changes?.listen((_) => _refresh());
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  Future<void> _load() {
    setState(() {
      _loading = true;
      _error = null;
    });
    return _refresh();
  }

  /// Tải lại mà không làm mờ danh sách đang xem.
  Future<void> _refresh() async {
    final request = ++_request;
    List<LoginDevice>? devices;
    try {
      devices = await widget.repository.list();
    } catch (_) {}
    // Có lần tải mới hơn thì kết quả này đã cũ.
    if (!mounted || request != _request) return;
    setState(() {
      _loading = false;
      _devices = devices ?? _devices;
      _error = devices == null
          ? AppLocalizations.of(context).devicesLoadFailed
          : null;
    });
  }

  Future<void> _revoke(LoginDevice device) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(
          device.signedIn ? l10n.devicesRevokeTitle : l10n.devicesForgetTitle,
        ),
        content: Text(l10n.devicesRevokeMessage),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.devicesCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(device.signedIn ? l10n.authLogout : l10n.devicesForget),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loading = true);
    try {
      await widget.repository.revoke(device.id);
      await _load();
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = l10n.devicesRevokeFailed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return AppScaffold(
      backgroundColor: palette.background,
      navigationBar: AppNavigationBar(middle: Text(l10n.devicesTitle)),
      child: SafeArea(
        child: LoadingOverlay(
          loading: _loading,
          child: CustomScrollView(
            // Ít thiết bị vẫn vuốt xuống tải lại được.
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverRefreshControl(onRefresh: _refresh),
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.screenH),
                sliver: SliverList.list(
                  children: [
                    if (_error != null) ...[
                      Text(
                        _error!,
                        style: AppTextStyles.body.copyWith(
                          color: palette.danger,
                        ),
                      ),
                      CupertinoButton(
                        onPressed: _load,
                        child: Text(l10n.devicesRetry),
                      ),
                    ],
                    // Giữ chỗ cho vòng xoay khi chưa có dữ liệu.
                    if (_devices == null && _loading)
                      const SizedBox(height: 120),
                    for (final (i, device)
                        in (_devices ?? const <LoginDevice>[]).indexed) ...[
                      // Máy chủ xếp máy quen đã đăng xuất ở cuối.
                      if (!device.signedIn &&
                          (i == 0 || _devices![i - 1].signedIn))
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.sm,
                            bottom: AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.devicesTrusted,
                                style: AppTextStyles.headline.copyWith(
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                l10n.devicesTrustedHint,
                                style: AppTextStyles.label.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _DeviceCard(
                          device: device,
                          onRevoke: () => _revoke(device),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.device, required this.onRevoke});

  final LoginDevice device;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final seen = device.lastSeenAt;
    final detail = AppTextStyles.label.copyWith(color: palette.textSecondary);
    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                const [
                      'iPhone',
                      'Android',
                      'iPad',
                      'Android Tablet',
                    ].contains(device.os)
                    ? CupertinoIcons.device_phone_portrait
                    : CupertinoIcons.device_laptop,
                color: palette.accent,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  device.name.isEmpty ? l10n.devicesUnknown : device.name,
                  style: AppTextStyles.headline.copyWith(
                    color: palette.textPrimary,
                    fontSize: 15,
                  ),
                ),
              ),
              if (device.current)
                StatusBadge(
                  label: l10n.devicesCurrent,
                  tone: StatusTone.success,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (seen != null)
            Text(
              l10n.devicesLastSeen(
                DateFormat('HH:mm dd/MM/yyyy').format(seen.toLocal()),
              ),
              style: detail,
            ),
          Text(
            device.location == null
                ? l10n.devicesNoPlace
                : l10n.devicesPlace(device.location!),
            style: detail,
          ),
          if (device.ip != null) Text('IP: ${device.ip}', style: detail),
          if (!device.current)
            Align(
              alignment: Alignment.centerRight,
              child: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: onRevoke,
                child: Text(
                  device.signedIn ? l10n.authLogout : l10n.devicesForget,
                  style: AppTextStyles.body.copyWith(
                    color: palette.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
