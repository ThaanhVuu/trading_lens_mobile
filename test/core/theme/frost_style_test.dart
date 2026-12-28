import 'dart:math' as math;

import 'package:byte_trading_mobile/core/settings/app_settings_cubit.dart';
import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:byte_trading_mobile/core/theme/frost_tone.dart';
import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_painter.dart';
import 'package:byte_trading_mobile/core/widget/frost/frost_switch.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/liquid_tab_bar.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

List<Color> _faces(FrostTone tone) => [tone.face, tone.faceDeep, tone.faceEdge];

Widget _app(Widget child, {double width = 400, double textScale = 1}) =>
    CupertinoApp(
      theme: const CupertinoThemeData(brightness: Brightness.light),
      builder: (context, app) => AppStyleScope(
        style: AppStyle.frost,
        child: MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: app!,
        ),
      ),
      home: Center(
        child: SizedBox(width: width, child: child),
      ),
    );

void main() {
  test('text stays readable on every frosted surface', () {
    final tooFaint = <String>[];
    for (final (name, palette, market, material) in [
      (
        'light',
        AppPalette.frostLight,
        MarketColors.frostLight,
        FrostMaterial.day,
      ),
      (
        'dark',
        AppPalette.frostDark,
        MarketColors.frostDark,
        FrostMaterial.night,
      ),
    ]) {
      final cards = [
        for (final ground in material.ground) ...[
          ground,
          for (final fill in material.clear.fill)
            Color.alphaBlend(fill, ground),
        ],
      ];
      final marketColors = {
        'up': market.up,
        'down': market.down,
        'reference': market.reference,
        'ceiling': market.ceiling,
        'floor': market.floor,
      };
      final statusColors = {
        'danger': palette.danger,
        'success': palette.statusSuccess,
        'warning': palette.statusWarning,
        'info': palette.statusInfo,
      };
      void check(String role, Color text, Iterable<Color> backgrounds) {
        for (final background in backgrounds) {
          final ratio = _contrast(text, background);
          if (ratio < 4.5) {
            tooFaint.add('$name $role: ${ratio.toStringAsFixed(2)}');
          }
        }
      }

      check('textPrimary', palette.textPrimary, [
        ...cards,
        ..._faces(material.neutral),
        ..._faces(material.groove),
      ]);
      check('textSecondary', palette.textSecondary, cards);
      check('accent', palette.accent, [...cards, ..._faces(material.neutral)]);
      check('onAccent', palette.onAccent, [
        ..._faces(material.primary),
        for (final tint in material.grooveActive)
          Color.alphaBlend(tint, material.groove.face),
      ]);
      for (final MapEntry(:key, :value) in {
        ...marketColors,
        ...statusColors,
      }.entries) {
        check(key, value, [
          ...cards,
          ..._faces(FrostTone.tinted(value, dark: material.dark)),
        ]);
      }
    }
    expect(tooFaint, isEmpty);
  });

  test('the frosted style is remembered and unknown names fall back', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await AppSettingsCubit(prefs).setStyle(AppStyle.frost);
    expect(AppSettingsCubit(prefs).state.style, AppStyle.frost);
    await prefs.setString('app_style', 'something-else');
    expect(AppSettingsCubit(prefs).state.style, AppStyle.neumorphic);
  });

  testWidgets('the tab bar fits long labels, large text and small screens', (
    tester,
  ) async {
    var tapped = -1;
    for (final (width, scale) in [(288.0, 1.0), (380.0, 1.0), (288.0, 2.0)]) {
      await tester.pumpWidget(
        _app(
          width: width,
          textScale: scale,
          LiquidTabBar(
            currentIndex: 1,
            onTap: (i) => tapped = i,
            items: [
              for (final label in [
                'Tổng quan',
                'Thị trường',
                'Tin tức',
                'Theo dõi',
                'Cá nhân',
              ])
                LiquidTabItem(icon: CupertinoIcons.star, label: label),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Cá nhân'));
      expect(tapped, 4);
      tapped = -1;
    }
  });

  testWidgets('the active segment follows the selected item', (tester) async {
    var selected = 'a';
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => NeuSegmentedGroove<String>(
            items: const ['a', 'b', 'c', 'd'],
            selected: selected,
            onChanged: (value) => setState(() => selected = value),
            labelBuilder: (value) => value,
          ),
        ),
      ),
    );
    (double, double)? segment() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((paint) => paint.painter)
        .whereType<FrostPainter>()
        .single
        .segment;
    expect(segment(), (0.0, 0.25));
    await tester.tap(find.text('c'));
    await tester.pumpAndSettle();
    expect(selected, 'c');
    expect(segment(), (0.5, 0.75));
  });

  testWidgets('the switch toggles by tap and by drag', (tester) async {
    var on = false;
    await tester.pumpWidget(
      _app(
        Center(
          child: StatefulBuilder(
            builder: (context, setState) => AppSwitch(
              value: on,
              onChanged: (value) => setState(() => on = value),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(AppSwitch));
    await tester.pumpAndSettle();
    expect(on, isTrue);
    await tester.fling(find.byType(AppSwitch), const Offset(-40, 0), 800);
    await tester.pumpAndSettle();
    expect(on, isFalse);
  });

  testWidgets('the round back button leaves the screen', (tester) async {
    await tester.pumpWidget(
      _app(
        width: 400,
        Builder(
          builder: (context) => CupertinoButton(
            onPressed: () => Navigator.of(context).push(
              CupertinoPageRoute<void>(
                builder: (_) => const AppScaffold(
                  navigationBar: AppNavigationBar(middle: Text('Detail')),
                  child: Text('Body'),
                ),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(FrostGround), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Body')).dy,
      greaterThan(tester.getBottomLeft(find.text('Detail')).dy),
    );
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Detail'), findsNothing);
  });
}
