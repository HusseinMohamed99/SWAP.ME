import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/helpers/extensions/string_x.dart';
import 'package:swap_me/core/network/api_result.dart';
import 'package:swap_me/core/preferences/app_preferences_cubit.dart';
import 'package:swap_me/core/theming/color_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('StringX', () {
    test('isNullOrEmpty covers null, empty and whitespace', () {
      expect(null.isNullOrEmpty, isTrue);
      expect(''.isNullOrEmpty, isTrue);
      expect('  '.isNullOrEmpty, isTrue);
      expect('x'.isNullOrEmpty, isFalse);
    });

    test('capitalized is safe on empty strings', () {
      expect(''.capitalized, '');
      expect('swap'.capitalized, 'Swap');
    });
  });

  group('ColorManager.fromServerHex', () {
    test('parses valid hex and falls back on garbage', () {
      expect(
        ColorManager.fromServerHex('#004A86', fallback: Colors.red),
        const Color(0xFF004A86),
      );
      expect(
        ColorManager.fromServerHex('nope', fallback: Colors.red),
        Colors.red,
      );
      expect(
        ColorManager.fromServerHex(null, fallback: Colors.red),
        Colors.red,
      );
    });
  });

  group('safeCall / ApiResult', () {
    test('success carries data', () async {
      final result = await safeCall(() async => 42);
      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 42);
    });

    test('throws become failure values, not exceptions', () async {
      final result = await safeCall<int>(() async => throw Exception('boom'));
      expect(result.isSuccess, isFalse);
      expect(result.dataOrNull, isNull);
      final message = result.when(
        success: (_) => 'ok',
        failure: (error) => error.message,
      );
      expect(message, contains('boom'));
    });
  });

  group('AppPreferencesCubit', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await CachingHelper.init();
    });

    test('defaults to Arabic + light, synchronously', () {
      final cubit = AppPreferencesCubit();
      expect(cubit.state.locale.languageCode, 'ar');
      expect(cubit.state.themeMode, ThemeMode.light);
      cubit.close();
    });

    test('persists language and theme choices', () async {
      final cubit = AppPreferencesCubit();
      await cubit.setLanguage('en');
      await cubit.setThemeMode(ThemeMode.dark);
      expect(cubit.state.locale.languageCode, 'en');
      expect(cubit.state.themeMode, ThemeMode.dark);

      final restored = AppPreferencesCubit();
      expect(restored.state.locale.languageCode, 'en');
      expect(restored.state.themeMode, ThemeMode.dark);
      await cubit.close();
      await restored.close();
    });

    test('defensive parsing of stored values', () async {
      SharedPreferences.setMockInitialValues({
        'language_code': 'xx',
        'theme_mode': 'purple',
      });
      await CachingHelper.init();
      final cubit = AppPreferencesCubit();
      expect(cubit.state.locale.languageCode, 'ar');
      expect(cubit.state.themeMode, ThemeMode.light);
      await cubit.close();
    });
  });
}
