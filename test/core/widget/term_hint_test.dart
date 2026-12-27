import 'package:byte_trading_mobile/core/router/app_router.dart';
import 'package:byte_trading_mobile/core/widget/hint/market_term.dart';
import 'package:byte_trading_mobile/core/widget/hint/term_hint.dart';
import 'package:byte_trading_mobile/core/widget/quick_actions.dart';
import 'package:byte_trading_mobile/feature/handbook/handbook_screen.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

Future<void> _pump(WidgetTester tester, Widget home) => tester.pumpWidget(
  CupertinoApp.router(
    locale: const Locale('vi'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => CupertinoPageScaffold(child: Center(child: home)),
        ),
        GoRoute(
          path: AppRouter.handbook,
          builder: (_, _) => const HandbookScreen(),
        ),
      ],
    ),
  ),
);

void _smallScreenLargeText(WidgetTester tester) {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 1.6;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('tapping a title explains it, then opens the guide', (
    tester,
  ) async {
    await _pump(tester, const SectionTitle('Định giá', terms: [MarketTerm.pe]));
    await tester.tap(find.text('Định giá'));
    await tester.pumpAndSettle();
    expect(find.textContaining('gấp mấy lần lợi nhuận'), findsOneWidget);

    await tester.tap(find.text('Xem cả sổ tay'));
    await tester.pumpAndSettle();
    expect(find.text('Sổ tay cho người mới'), findsOneWidget);
    expect(find.text('Cổ phiếu và mã'), findsOneWidget);
  });

  testWidgets('a title without terms has no hint', (tester) async {
    await _pump(tester, const SectionTitle('Tin tức'));
    expect(find.byType(HintIcon), findsNothing);
  });

  testWidgets('the whole guide fits a small screen with large text', (
    tester,
  ) async {
    _smallScreenLargeText(tester);
    await _pump(tester, const HandbookScreen());
    await tester.scrollUntilVisible(
      find.text('Tập trước khi dùng tiền thật'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('quick actions fit a small screen and run', (tester) async {
    _smallScreenLargeText(tester);
    var tapped = '';
    await _pump(
      tester,
      QuickActions([
        for (final label in ['Hỏi AI', 'Đầu tư thử', 'Danh mục ảo', 'Kiểm thử'])
          (
            icon: CupertinoIcons.book,
            label: label,
            onTap: () => tapped = label,
          ),
      ]),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Danh mục ảo'));
    expect(tapped, 'Danh mục ảo');
  });
}
