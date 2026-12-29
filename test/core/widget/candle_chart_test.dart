import 'package:byte_trading_mobile/core/widget/chart/candle_chart.dart';
import 'package:byte_trading_mobile/l10n/app_localizations.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Nến i đóng cửa ở 10.000 + 100i, nên số trên bảng cho biết nến nào.
  List<ChartBar> bars(int n) => [
    for (var i = 0; i < n; i++)
      ChartBar(
        time: DateTime(2026, 1, 1 + i),
        open: 9950 + i * 100,
        high: 10050 + i * 100,
        low: 9900 + i * 100,
        close: 10000 + i * 100,
        volume: 1000 + i,
      ),
  ];

  Future<void> pump(WidgetTester tester, int n) => tester.pumpWidget(
    CupertinoApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: CupertinoPageScaffold(
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 292, child: CandleChart(bars: bars(n))),
        ),
      ),
    ),
  );

  // Vùng nến rộng 240 (292 trừ cột giá).
  Offset at(WidgetTester tester, double x) =>
      tester.getTopLeft(
        find.descendant(
          of: find.byType(CandleChart),
          matching: find.byType(LayoutBuilder),
        ),
      ) +
      Offset(x, 100);

  testWidgets('tap keeps a candle selected, tap again clears it', (
    tester,
  ) async {
    await pump(tester, 24);
    expect(find.text('12.300'), findsOneWidget);

    await tester.tapAt(at(tester, 55)); // 10 px mỗi nến: nến thứ 6
    await tester.pumpAndSettle();
    expect(find.text('06/01/2026'), findsOneWidget);
    expect(find.text('10.500'), findsOneWidget);
    expect(find.text('+0,96 %'), findsOneWidget);

    await tester.tapAt(at(tester, 55));
    await tester.pumpAndSettle();
    expect(find.text('24/01/2026'), findsOneWidget);
  });

  testWidgets('selection survives releasing a long press and a new candle', (
    tester,
  ) async {
    await pump(tester, 24);
    await tester.longPressAt(at(tester, 55));
    await tester.pumpAndSettle();
    expect(find.text('06/01/2026'), findsOneWidget);

    await pump(tester, 25);
    expect(find.text('06/01/2026'), findsOneWidget);
  });

  testWidgets('arrows step past the left edge of the window', (tester) async {
    await pump(tester, 60); // khung 48 nến, nến đầu khung là 13/01
    await tester.tapAt(at(tester, 2));
    await tester.pumpAndSettle();
    expect(find.text('13/01/2026'), findsOneWidget);

    await tester.tap(find.byIcon(CupertinoIcons.chevron_left));
    await tester.pumpAndSettle();
    expect(find.text('12/01/2026'), findsOneWidget);
    // Khung đã kéo theo: nến đầu khung giờ là 12/01, chạm vào là bỏ chọn.
    await tester.tapAt(at(tester, 2));
    await tester.pumpAndSettle();
    expect(find.text('12/01/2026'), findsNothing);
  });

  testWidgets('holding and moving changes the selected candle', (tester) async {
    await pump(tester, 24);
    RenderObject chart() => tester.renderObject(
      find
          .descendant(
            of: find.byType(CandleChart),
            matching: find.byType(CustomPaint),
          )
          .last,
    );

    final gesture = await tester.startGesture(at(tester, 55));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('06/01/2026'), findsOneWidget);
    // Hai đường đứt, dấu cộng, nhãn giá và nhãn ngày.
    expect(
      chart(),
      paints
        ..line()
        ..rrect()
        ..paragraph()
        ..rrect()
        ..paragraph(),
    );

    await gesture.moveTo(at(tester, 105));
    await tester.pump();
    expect(find.text('11/01/2026'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('11/01/2026'), findsOneWidget);
  });

  // Đường ngang vẽ sau đường dọc; dấu cộng nằm đúng giao điểm.
  Offset cross(WidgetTester tester) {
    late Offset center;
    expect(
      tester.renderObject(
        find
            .descendant(
              of: find.byType(CandleChart),
              matching: find.byType(CustomPaint),
            )
            .last,
      ),
      paints..something((method, args) {
        if (method != #drawLine) return false;
        final from = args[0] as Offset;
        final to = args[1] as Offset;
        if ((to - from).distance != 12) return false;
        center = (from + to) / 2;
        return true;
      }),
    );
    return center;
  }

  testWidgets('changing candle snaps the price line to the close', (
    tester,
  ) async {
    await pump(tester, 24);
    final origin = at(tester, 0) - const Offset(0, 100);
    await tester.tapAt(at(tester, 55));
    await tester.pumpAndSettle();
    final close = cross(tester);
    expect(close.dx, 55);

    // Nhãn giá: kéo ngay không cần giữ, nến đang chọn giữ nguyên.
    var gesture = await tester.startGesture(origin + Offset(260, close.dy));
    await gesture.moveTo(origin + Offset(200, close.dy - 40));
    await tester.pump();
    expect(cross(tester), Offset(55, close.dy - 40));
    expect(find.text('06/01/2026'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();

    // Nhãn ngày: sang nến khác thì giá về giá đóng cửa của nến đó.
    gesture = await tester.startGesture(origin + const Offset(70, 226));
    await gesture.moveTo(origin + const Offset(120, 150));
    await tester.pump();
    expect(find.text('11/01/2026'), findsOneWidget);
    final next = cross(tester);
    expect(next.dx, 105);
    expect(next.dy, lessThan(close.dy));
    // Quay lại nến cũ thì vẫn là giá đóng cửa, không phải chỗ đã kéo.
    await gesture.moveTo(origin + const Offset(70, 150));
    await tester.pump();
    expect(cross(tester), close);
    await gesture.moveTo(origin + const Offset(280, 150));
    await tester.pump();
    expect(find.text('24/01/2026'), findsOneWidget);
    await gesture.moveTo(origin + const Offset(120, 150));
    await gesture.up();
    await tester.pumpAndSettle();

    // Dấu cộng: chỉ đổi nến, kéo lên xuống không đổi giá.
    gesture = await tester.startGesture(origin + next);
    await gesture.moveTo(origin + next + const Offset(0, 50));
    await tester.pump();
    expect(cross(tester), next);
    await gesture.up();
  });

  testWidgets('only one label can be dragged at a time', (tester) async {
    await pump(tester, 24);
    final origin = at(tester, 0) - const Offset(0, 100);
    await tester.tapAt(at(tester, 55));
    await tester.pumpAndSettle();
    final close = cross(tester);

    final price = await tester.startGesture(origin + Offset(260, close.dy));
    await price.moveTo(origin + Offset(260, close.dy - 40));
    await tester.pump();
    final date = await tester.startGesture(
      origin + const Offset(70, 226),
      pointer: 9,
    );
    await date.moveTo(origin + const Offset(120, 226));
    await tester.pump();
    expect(cross(tester), Offset(55, close.dy - 40));

    // Thả nhãn giá rồi thì kéo nhãn ngày lại được.
    await date.up();
    await price.up();
    await tester.pump();
    await tester.dragFrom(origin + const Offset(70, 226), const Offset(50, 0));
    await tester.pumpAndSettle();
    expect(find.text('11/01/2026'), findsOneWidget);
  });

  testWidgets('dragging the price label does not scroll the page', (
    tester,
  ) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ListView(
          controller: scroll,
          children: [
            CandleChart(bars: bars(24)),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    await tester.tapAt(at(tester, 55));
    await tester.pumpAndSettle();
    final right = tester.getTopRight(find.byType(CandleChart)).dx - 20;
    await tester.dragFrom(
      Offset(right, at(tester, 0).dy - 100 + cross(tester).dy),
      const Offset(0, -60),
    );
    await tester.pumpAndSettle();
    expect(scroll.offset, 0);
  });

  testWidgets('indicator lines are cut at the edge of the price area', (
    tester,
  ) async {
    await tester.pumpWidget(
      CupertinoApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 292,
            child: CandleChart(
              bars: bars(24),
              height: 200,
              overlays: [
                IndicatorOverlaySeries(
                  label: 'BOLLINGER',
                  color: const Color(0xFF123456),
                  valuesByIndex: {for (var i = 0; i < 24; i++) i: 90000.0 - i},
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(
      find.descendant(
        of: find.byType(CandleChart),
        matching: find.byType(CustomPaint),
      ),
      paints
        ..clipRect(rect: const Rect.fromLTWH(0, 0, 240, 156))
        ..path(color: const Color(0xFF123456)),
    );
  });
}
