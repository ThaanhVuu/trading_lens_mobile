import 'package:byte_trading_mobile/core/widget/input_field.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the next key moves to the following field', (tester) async {
    String? second;
    var lost = 0;
    await tester.pumpWidget(
      CupertinoApp(
        home: CupertinoPageScaffold(
          child: Column(
            children: [
              InputField(
                placeholder: 'first',
                icon: CupertinoIcons.person,
                textInputAction: TextInputAction.next,
                onFocusLost: () => lost++,
              ),
              InputField(
                placeholder: 'second',
                icon: CupertinoIcons.lock,
                onSubmitted: (text) => second = text,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byType(CupertinoTextField).first);
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();
    expect(lost, 1);

    tester.testTextInput.enterText('secret');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(second, 'secret');
  });
}
