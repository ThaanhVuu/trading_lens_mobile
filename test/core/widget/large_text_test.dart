import 'package:byte_trading_mobile/core/widget/market/change_chip.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the change chip is tall enough for large text', (tester) async {
    await tester.pumpWidget(
      CupertinoApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Center(child: ChangeChip(changePct: 1.5, height: 20)),
      ),
    );
    final chip = tester.getSize(find.byType(ChangeChip));
    final text = tester.getSize(find.byType(Text));
    expect(chip.height, greaterThanOrEqualTo(text.height));
  });
}
