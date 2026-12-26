import 'dart:async';

import 'package:byte_trading_mobile/core/http/api_endpoint.dart';
import 'package:byte_trading_mobile/core/http/api_exception.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_text_styles.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_alert_dialog.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_section_card.dart';
import 'package:byte_trading_mobile/core/widget/status_badge.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

/// Một lần chạy của container ml (ml/jobs.py).
class MlRun {
  const MlRun({
    required this.pipeline,
    required this.trigger,
    required this.status,
    required this.stepIndex,
    required this.stepCount,
    required this.step,
    this.startedAt,
    this.finishedAt,
    this.error,
  });

  factory MlRun.fromJson(Map<String, dynamic> json) => MlRun(
    pipeline: json['pipeline'] as String,
    trigger: json['trigger'] as String,
    status: json['status'] as String,
    step: json['step'] as String? ?? '',
    stepIndex: json['stepIndex'] as int? ?? 0,
    stepCount: json['stepCount'] as int? ?? 0,
    startedAt: DateTime.tryParse(json['startedAt'] as String? ?? ''),
    finishedAt: DateTime.tryParse(json['finishedAt'] as String? ?? ''),
    error: json['error'] as String?,
  );

  final String pipeline;
  final String trigger;
  final String status;
  final String step;
  final int stepIndex;
  final int stepCount;
  final DateTime? startedAt;
  final DateTime? finishedAt;
  final String? error;

  bool get running => status == 'RUNNING';
}

class MlJobsRepository {
  MlJobsRepository(this._dio);

  final Dio _dio;

  /// Lần chạy gần nhất của từng pipeline (`daily`, `crypto`).
  Future<Map<String, MlRun>> status() =>
      _parse(() => _dio.get<Map<String, dynamic>>(ApiEndpoints.mlStatus));

  Future<Map<String, MlRun>> run(String pipeline) => _parse(
    () => _dio.post<Map<String, dynamic>>(ApiEndpoints.mlRun(pipeline)),
  );

  Future<Map<String, MlRun>> _parse(
    Future<Response<Map<String, dynamic>>> Function() request,
  ) async {
    try {
      final last = (await request()).data?['last'] as Map<String, dynamic>?;
      return {
        for (final entry in (last ?? const {}).entries)
          entry.key: MlRun.fromJson(entry.value as Map<String, dynamic>),
      };
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

/// Thẻ "Xếp hạng & dự báo" ở màn đồng bộ: xem lần chạy gần nhất và chạy tay.
class MlJobsCard extends StatefulWidget {
  const MlJobsCard({
    super.key,
    required this.repository,
    required this.canExecute,
    this.pollEvery = const Duration(seconds: 5),
  });

  final MlJobsRepository repository;
  final bool canExecute;
  final Duration pollEvery;

  @override
  State<MlJobsCard> createState() => _MlJobsCardState();
}

class _MlJobsCardState extends State<MlJobsCard> {
  static const _pipelines = ['daily', 'crypto'];

  Map<String, MlRun> _runs = const {};
  String? _errorKey;
  bool _starting = false;
  Timer? _timer;

  bool get _running => _runs.values.any((r) => r.running);

  @override
  void initState() {
    super.initState();
    _load(widget.repository.status);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load(Future<Map<String, MlRun>> Function() request) async {
    _timer?.cancel();
    try {
      final runs = await request();
      if (!mounted) return;
      setState(() {
        _runs = runs;
        _errorKey = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorKey = e.l10nKey);
    }
    _timer?.cancel();
    if (mounted && _running) {
      _timer = Timer(widget.pollEvery, () => _load(widget.repository.status));
    }
  }

  Future<void> _start(String pipeline) async {
    final l10n = AppLocalizations.of(context);
    // Bộ hằng ngày có thể gửi thông báo thật cho người theo dõi nên hỏi trước.
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(_name(l10n, pipeline)),
        content: Text(
          pipeline == 'daily' ? l10n.mlConfirmDaily : l10n.mlConfirmCrypto,
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.mlCancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.mlRunNow),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _starting = true);
    String? refused;
    await _load(() async {
      try {
        return await widget.repository.run(pipeline);
      } on ApiException catch (e) {
        refused = e.l10nKey;
        return widget.repository.status();
      }
    });
    if (!mounted) return;
    setState(() => _starting = false);
    if (refused != null) {
      await showCupertinoDialog<void>(
        context: context,
        builder: (ctx) => NeuAlertDialog(
          title: _name(l10n, pipeline),
          message: l10n.apiError(refused!),
          buttonText: l10n.commonOk,
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      );
    }
  }

  static String _name(AppLocalizations l10n, String pipeline) =>
      pipeline == 'daily' ? l10n.mlDaily : l10n.mlCrypto;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final muted = AppTextStyles.caption.copyWith(color: palette.textSecondary);

    return NeuSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.mlTitle,
            style: AppTextStyles.headline.copyWith(color: palette.textPrimary),
          ),
          Text(l10n.mlSchedule, style: muted),
          if (_errorKey != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.apiError(_errorKey!), style: muted),
            CupertinoButton(
              onPressed: () => _load(widget.repository.status),
              child: Text(l10n.mlReload),
            ),
          ],
          for (final pipeline in _pipelines) ...[
            const SizedBox(height: AppSpacing.md),
            _row(l10n, pipeline, muted),
          ],
        ],
      ),
    );
  }

  Widget _row(AppLocalizations l10n, String pipeline, TextStyle muted) {
    final palette = context.palette;
    final run = _runs[pipeline];
    final time = run?.finishedAt ?? run?.startedAt;
    final when = time == null
        ? ''
        : DateFormat('dd/MM HH:mm').format(time.toLocal());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _name(l10n, pipeline),
                style: AppTextStyles.body.copyWith(color: palette.textPrimary),
              ),
            ),
            if (run != null)
              StatusBadge(
                label: switch (run.status) {
                  'RUNNING' => '${run.stepIndex}/${run.stepCount}',
                  'SUCCESS' => l10n.mlSuccess,
                  _ => l10n.mlFailed,
                },
                tone: switch (run.status) {
                  'RUNNING' => StatusTone.warning,
                  'SUCCESS' => StatusTone.success,
                  _ => StatusTone.danger,
                },
              ),
          ],
        ),
        Text(
          run == null
              ? l10n.mlNeverRun
              : '$when · ${run.trigger == 'MANUAL' ? l10n.mlManual : l10n.mlScheduled}'
                    '${run.running || run.status == 'FAILED' ? ' · ${run.step}' : ''}',
          style: muted,
        ),
        if (run?.error != null)
          Text(
            run!.error!,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        if (widget.canExecute) ...[
          const SizedBox(height: AppSpacing.sm),
          NeuPressable(
            height: 44,
            radius: AppRadius.pill,
            onPressed: _starting || _running ? null : () => _start(pipeline),
            child: Text(
              l10n.mlRunNow,
              style: AppTextStyles.body.copyWith(
                color: _starting || _running
                    ? palette.textSecondary
                    : palette.accent,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
