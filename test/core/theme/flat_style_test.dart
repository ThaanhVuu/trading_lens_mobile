import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/flat/flat_surface.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/liquid_tab_bar.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_box.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_chip.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_inset.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_pressable.dart';
import 'package:byte_trading_mobile/core/widget/neu/neu_segmented_groove.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  test('text stays readable on flat surfaces', () {
    final tooFaint = <String>[];
    for (final (name, p, m) in [
      ('tv dark', AppPalette.tradingViewDark, MarketColors.tradingViewDark),
      ('tv light', AppPalette.tradingViewLight, MarketColors.tradingViewLight),
      ('ssi dark', AppPalette.ssiDark, MarketColors.ssiDark),
      ('ssi light', AppPalette.ssiLight, MarketColors.light),
    ]) {
      final all = [p.background, p.surface, p.surfaceElevated, p.glassSunken];
      for (final (role, color, backgrounds) in [
        ('primary', p.textPrimary, all),
        ('secondary', p.textSecondary, all),
        ('accent', p.accent, all),
        ('danger', p.danger, all),
        ('success', p.statusSuccess, all),
        ('warning', p.statusWarning, all),
        ('info', p.statusInfo, all),
        ('onAccent', p.onAccent, [p.accentFill]),
        ('up', m.up, all),
        ('down', m.down, all),
        ('reference', m.reference, all),
        ('ceiling', m.ceiling, all),
        ('floor', m.floor, all),
      ]) {
        for (final (i, background) in backgrounds.indexed) {
          final ratio = _contrast(color, background);
          if (ratio < 4.5) {
            tooFaint.add('$name $role[$i]: ${ratio.toStringAsFixed(2)}');
          }
        }
      }
    }
    expect(tooFaint, isEmpty);
  });

  for (final style in [AppStyle.tradingView, AppStyle.ssi]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        '${style.name} ${brightness.name} draws flat and docks tabs',
        (tester) async {
          var tab = 0;
          await tester.pumpWidget(
            CupertinoApp(
              theme: CupertinoThemeData(brightness: brightness),
              builder: (_, child) => AppStyleScope(style: style, child: child!),
              home: Builder(
                builder: (context) {
                  final margin = LiquidTabBar.marginOf(context);
                  return AppScaffold(
                    backgroundColor: context.palette.background,
                    navigationBar: const AppNavigationBar(
                      middle: Text('Title'),
                    ),
                    child: Stack(
                      children: [
                        ListView(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          children: [
                            const NeuBox(
                              padding: EdgeInsets.all(AppSpacing.lg),
                              child: Text('Card'),
                            ),
                            const NeuInset(height: 48, child: Text('Field')),
                            NeuPressable(
                              height: AppSizes.buttonHeight,
                              fill: context.palette.accent,
                              onPressed: () {},
                              child: const Text('Button'),
                            ),
                            NeuChip(
                              label: 'Chip',
                              selected: true,
                              onTap: () {},
                            ),
                            NeuSegmentedGroove<String>(
                              items: const ['One', 'Two'],
                              selected: 'One',
                              onChanged: (_) {},
                              labelBuilder: (item) => item,
                            ),
                          ],
                        ),
                        Positioned(
                          left: margin.left,
                          right: margin.right,
                          bottom: margin.bottom,
                          child: LiquidTabBar(
                            currentIndex: 0,
                            onTap: (i) => tab = i,
                            items: const [
                              LiquidTabItem(
                                icon: CupertinoIcons.house,
                                label: 'Home',
                              ),
                              LiquidTabItem(
                                icon: CupertinoIcons.chart_bar,
                                label: 'Market',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          );
          expect(tester.takeException(), isNull);
          expect(find.byType(FlatSurface), findsAtLeastNWidgets(4));

          final palette = AppPalette.of(style, brightness);
          final button = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(NeuPressable),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          expect(
            (button.decoration as BoxDecoration).color,
            isSameColorAs(palette.accentFill),
          );

          final bar = tester.getRect(find.byType(LiquidTabBar));
          final screen = tester.getRect(find.byType(CupertinoApp));
          expect(bar.bottom, screen.bottom);
          expect(bar.width, screen.width);
          await tester.tap(find.text('Market'));
          expect(tab, 1);
        },
      );
    }
  }
}
