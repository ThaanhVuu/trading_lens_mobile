import 'package:byte_trading_mobile/core/widget/market/symbol_search_field.dart';
import 'package:byte_trading_mobile/feature/market/market_repository.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('chỉ gọi search sau khi ngừng gõ 800ms, bấm gợi ý thì điền mã', (
    tester,
  ) async {
    final calls = <String>[];
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CupertinoPageScaffold(
          child: SymbolSearchField(
            controller: controller,
            search: (q) async {
              calls.add(q);
              return const [
                SymbolView(
                  code: 'FPT',
                  name: 'CTCP Tập đoàn FPT',
                  exchange: 'HOSE',
                ),
              ];
            },
            placeholder: 'Mã',
            icon: CupertinoIcons.tag,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(CupertinoTextField), 'F');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(CupertinoTextField), 'FP');
    await tester.pump(const Duration(milliseconds: 799));
    expect(calls, isEmpty);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(calls, ['FP']);

    await tester.tap(find.text('Tập đoàn FPT'));
    await tester.pumpAndSettle();
    expect(controller.text, 'FPT');
    expect(find.text('Tập đoàn FPT'), findsNothing);
  });

  testWidgets('có onSelected thì bấm gợi ý là chọn luôn và xoá ô', (
    tester,
  ) async {
    final selected = <String>[];
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CupertinoPageScaffold(
          child: SymbolSearchField(
            controller: controller,
            search: (q) async => const [
              SymbolView(
                code: 'FPT',
                name: 'CTCP Tập đoàn FPT',
                exchange: 'HOSE',
              ),
            ],
            placeholder: 'Mã',
            icon: CupertinoIcons.add,
            onSelected: selected.add,
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(CupertinoTextField), 'FP');
    await tester.pump(SymbolSearchField.debounce);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tập đoàn FPT'));
    await tester.pumpAndSettle();

    expect(selected, ['FPT']);
    expect(controller.text, isEmpty);
    expect(find.text('Tập đoàn FPT'), findsNothing);
  });

  testWidgets('hiện tên công ty; chạm lại rồi gõ thì thay toàn bộ chữ cũ', (
    tester,
  ) async {
    final codes = <String>[];
    final controller = TextEditingController(text: 'FPT');
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CupertinoPageScaffold(
          child: SymbolSearchField(
            controller: controller,
            search: (q) async => const [
              SymbolView(
                code: 'FPT',
                name: 'CTCP Tập đoàn FPT',
                exchange: 'HOSE',
              ),
            ],
            placeholder: 'Mã',
            icon: CupertinoIcons.tag,
            onCodeChanged: codes.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(controller.text, 'Tập đoàn FPT');

    await tester.tap(find.byType(CupertinoTextField));
    await tester.pumpAndSettle();
    expect(
      controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 12),
    );

    // Gõ đè lên vùng đang bôi đen, như bàn phím thật.
    tester.testTextInput.enterText('vnm');
    await tester.pump(SymbolSearchField.debounce);
    await tester.pumpAndSettle();
    expect(controller.text, 'vnm');
    expect(codes.last, 'VNM');

    await tester.tap(find.text('Tập đoàn FPT'));
    await tester.pumpAndSettle();
    expect(controller.text, 'Tập đoàn FPT');
    expect(codes.last, 'FPT');
  });
}
