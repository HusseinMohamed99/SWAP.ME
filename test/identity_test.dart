import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/constants/app_assets.dart';
import 'package:swap_me/core/theming/color_manager.dart';
import 'package:swap_me/core/widgets/icons/app_icon.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Baddilha identity palette', () {
    test('light and dark use the approved navy/blue/violet tokens', () {
      expect(ColorManager.light.primary, const Color(0xFF2F6BFF));
      expect(ColorManager.light.accent, const Color(0xFF7B4CF0));
      expect(ColorManager.light.navy, const Color(0xFF0E0F4F));
      expect(ColorManager.light.background, const Color(0xFFEEF2FF));
      expect(ColorManager.dark.background, const Color(0xFF070A24));
      expect(ColorManager.dark.primary, const Color(0xFF5B8DEF));
    });
  });

  group('Localization', () {
    test('ar/en ARB keys match and titles are localized', () async {
      final ar = jsonDecode(
        await File('lib/core/localization/app_ar.arb').readAsString(),
      ) as Map<String, dynamic>;
      final en = jsonDecode(
        await File('lib/core/localization/app_en.arb').readAsString(),
      ) as Map<String, dynamic>;
      expect(ar.keys.toSet(), en.keys.toSet());
      expect(ar['appTitle'], 'بدّلها');
      expect(en['appTitle'], 'Baddilha');
      expect(ar.length, greaterThan(100));
    });
  });

  group('Custom icons and logo assets', () {
    test('every icon asset and the logo exist in the bundle', () async {
      for (final path in [
        ...AppAssets.allIcons,
        AppAssets.logo,
        AppAssets.logoSvg
      ]) {
        final data = await rootBundle.load(path);
        expect(data.lengthInBytes, greaterThan(0), reason: path);
      }
    });

    testWidgets('AppIcon renders a custom flat icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const Scaffold(body: AppIcon(AppAssets.iconSwap)),
        ),
      );
      expect(find.byType(AppIcon), findsOneWidget);
    });
  });
}
