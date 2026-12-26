import 'package:byte_trading_mobile/core/theme/app_theme.dart';
import 'package:byte_trading_mobile/feature/admin/sync/ml_jobs_card.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

MlRun _run(String status) => MlRun(
  pipeline: 'daily',
  trigger: 'MANUAL',
  status: status,
  step: 'publish.py',
  stepIndex: 4,
  stepCount: 6,
);

class _Repo extends MlJobsRepository {
  _Repo() : super(Dio());

  final started = <String>[];

  @override
  Future<Map<String, MlRun>> status() async =>
      started.isEmpty ? {} : {'daily': _run('SUCCESS')};

  @override
  Future<Map<String, MlRun>> run(String pipeline) async {
    started.add(pipeline);
    return {'daily': _run('RUNNING')};
  }
}

void main() {
  testWidgets('confirms, starts, then polls until the run finishes', (
    tester,
  ) async {
    final repo = _Repo();
    await tester.pumpWidget(
      CupertinoApp(
        theme: AppTheme.theme(),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SingleChildScrollView(
          child: MlJobsCard(repository: repo, canExecute: true),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Chạy ngay').first);
    await tester.pumpAndSettle();
    expect(repo.started, isEmpty);
    await tester.tap(find.byType(CupertinoDialogAction).last);
    await tester.pumpAndSettle();
    expect(repo.started, ['daily']);
    expect(find.text('4/6'), findsOneWidget);

    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Xong'), findsOneWidget);
  });
}
