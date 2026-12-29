import 'dart:math' as math;

import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_spacing.dart';
import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:byte_trading_mobile/core/widget/app_nav_bar.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/lens/lens_glass.dart';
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
  test('text stays readable on the ground, cards and buttons', () {
    final tooFaint = <String>[];
    for (final (name, palette, market) in [
      ('dark', AppPalette.lensDark, MarketColors.glassDark),
      ('light', AppPalette.lensLight, MarketColors.light),
    ]) {
      for (final ground in palette.glassBackdrop) {
        final card = Color.alphaBlend(palette.surface, ground);
        final button = Color.lerp(card, const Color(0xFFFFFFFF), 0.06)!;
        final sunken = Color.alphaBlend(palette.glassSunken, card);
        final filled = Color.alphaBlend(
          palette.accent.withValues(alpha: 0.88),
          ground,
        );
        for (final (role, color, backgrounds) in [
          ('primary', palette.textPrimary, [ground, card, button, sunken]),
          ('secondary', palette.textSecondary, [ground, card, button, sunken]),
          ('accent', palette.accent, [ground, card, button, sunken]),
          ('danger', palette.danger, [ground, card, button]),
          ('onAccent', palette.onAccent, [filled]),
          ('up', market.up, [card]),
          ('down', market.down, [card]),
          ('reference', market.reference, [card]),
          ('ceiling', market.ceiling, [card]),
          ('floor', market.floor, [card]),
        ]) {
          for (final (i, background) in backgrounds.indexed) {
            final ratio = _contrast(color, background);
            if (ratio < 4.5) {
              tooFaint.add(
                '$name $role[$i] on $ground: ${ratio.toStringAsFixed(2)}',
              );
            }
          }
        }
      }
    }
    expect(tooFaint, isEmpty);
  });

  testWidgets('Liquid Glass 2 lays out exactly like Liquid Glass', (
    tester,
  ) async {
    Future<List<Rect>> layout(AppStyle style) async {
      await tester.pumpWidget(
        CupertinoApp(
          key: ValueKey(style),
          builder: (_, child) => AppStyleScope(style: style, child: child!),
          home: AppScaffold(
            navigationBar: AppNavigationBar(
              middle: const Text('Title'),
              trailing: NavIconButton(
                icon: CupertinoIcons.bell,
                onPressed: () {},
              ),
            ),
            child: ListView(
              children: [
                const NeuBox(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Text('Card'),
                ),
                const NeuInset(height: 48, child: Text('Field')),
                NeuPressable(
                  height: AppSizes.buttonHeight,
                  onPressed: () {},
                  child: const Text('Button'),
                ),
                NeuChip(label: 'Chip', selected: true, onTap: () {}),
                NeuSegmentedGroove<String>(
                  items: const ['One', 'Two'],
                  selected: 'One',
                  onChanged: (_) {},
                  labelBuilder: (item) => item,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      return [
        for (final text in ['Title', 'Card', 'Field', 'Button', 'Chip', 'Two'])
          tester.getRect(find.text(text)),
        tester.getRect(find.byIcon(CupertinoIcons.bell)),
      ];
    }

    final glass = await layout(AppStyle.glass);
    expect(find.byType(LensGlass), findsNothing);
    expect(await layout(AppStyle.lens), glass);
    expect(find.byType(LensGlass), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
