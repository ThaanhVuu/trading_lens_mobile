import 'dart:math' as math;

import 'package:byte_trading_mobile/core/settings/app_settings_cubit.dart';
import 'package:byte_trading_mobile/core/theme/app_colors.dart';
import 'package:byte_trading_mobile/core/theme/app_style.dart';
import 'package:byte_trading_mobile/core/theme/market_colors.dart';
import 'package:byte_trading_mobile/core/theme/theme_context.dart';
import 'package:byte_trading_mobile/core/widget/app_scaffold.dart';
import 'package:byte_trading_mobile/core/widget/liquid_glass/glass_surface.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance();
  final y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  test('text stays readable on every part of the glass background', () {
    for (final (name, palette, market) in [
      ('dark', AppPalette.glassDark, MarketColors.glassDark),
      ('light', AppPalette.glassLight, MarketColors.light),
    ]) {
      final surface = palette.surface;
      final top = surface.withValues(alpha: math.min(1, surface.a * 1.35));
      for (final backdrop in palette.glassBackdrop) {
        final card = Color.alphaBlend(surface, backdrop);
        final bright = Color.alphaBlend(top, backdrop);
        final sunken = Color.alphaBlend(palette.glassSunken, card);
        // Màu thị trường chỉ nằm trên thẻ; chữ thường nằm cả trên nền trần và rãnh.
        for (final (role, color, backgrounds) in [
          for (final (role, color) in [
            ('textPrimary', palette.textPrimary),
            ('textSecondary', palette.textSecondary),
            ('accent', palette.accent),
            ('danger', palette.danger),
          ])
            (role, color, [backdrop, card, bright, sunken]),
          for (final (role, color) in [
            ('up', market.up),
            ('down', market.down),
            ('reference', market.reference),
            ('ceiling', market.ceiling),
            ('floor', market.floor),
          ])
            (role, color, [card, bright]),
        ]) {
          for (final background in backgrounds) {
            expect(
              _contrast(color, background),
              greaterThanOrEqualTo(4.5),
              reason: '$name $role on $background',
            );
          }
        }
      }
    }
  });

  test('the chosen style is remembered', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    expect(AppSettingsCubit(prefs).state.style, AppStyle.glass);
    await AppSettingsCubit(prefs).setStyle(AppStyle.neumorphic);
    expect(AppSettingsCubit(prefs).state.style, AppStyle.neumorphic);
  });

  test('navigation bars pick readable status bar icons', () {
    // Cupertino chọn icon nhạt khi độ sáng của màu nền dưới 0.179, bỏ qua độ trong suốt.
    expect(
      AppPalette.glassLight.background.computeLuminance(),
      greaterThan(0.179),
    );
    expect(AppPalette.glassDark.background.computeLuminance(), lessThan(0.179));
  });

  testWidgets('content sits below the bar in both styles', (tester) async {
    double? top;
    for (final style in AppStyle.values) {
      await tester.pumpWidget(
        CupertinoApp(
          key: ValueKey(style),
          builder: (_, child) => AppStyleScope(style: style, child: child!),
          home: Builder(
            builder: (context) => AppScaffold(
              backgroundColor: context.palette.background,
              navigationBar: CupertinoNavigationBar(
                middle: const Text('Title'),
                backgroundColor: context.palette.background,
              ),
              child: const Align(
                alignment: Alignment.topLeft,
                child: Text('Body'),
              ),
            ),
          ),
        ),
      );
      expect(
        find.byType(GlassBackground),
        style == AppStyle.glass ? findsOneWidget : findsNothing,
      );
      final y = tester.getTopLeft(find.text('Body')).dy;
      top ??= y;
      expect(y, top);
    }
  });
}
