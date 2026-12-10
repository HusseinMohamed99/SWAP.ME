import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';
import 'package:swap_me/core/localization/app_localizations.dart';
import 'package:swap_me/core/remote_config/app_version_gate.dart';
import 'package:swap_me/core/remote_config/startup_gate.dart';
import 'package:swap_me/core/theming/theming_manager.dart';

RemoteConfigValues _values({
  String latest = '2.0.0',
  String min = '2.0.0',
  bool force = false,
  String ar = '',
  String en = '',
}) =>
    RemoteConfigValues(
      latestVersion: latest,
      minSupportedVersion: min,
      forceUpdate: force,
      maintenanceMessageAr: ar,
      maintenanceMessageEn: en,
    );

Widget _harness(GateDecision decision, {Locale locale = const Locale('en')}) {
  final navigatorKey = GlobalKey<NavigatorState>();
  return MaterialApp(
    navigatorKey: navigatorKey,
    locale: locale,
    theme: ThemingManager.light,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => StartupGate(
      decision: decision,
      navigatorKey: navigatorKey,
      child: child ?? const SizedBox.shrink(),
    ),
    home: const Scaffold(body: Center(child: Text('HOME'))),
  );
}

void main() {
  group('version comparison', () {
    test('orders dotted versions numerically, not lexically', () {
      expect(compareVersions('2.0.0', '2.0.0'), 0);
      expect(compareVersions('2.0', '2.0.0'), 0);
      expect(compareVersions('1.9.9', '2.0.0'), lessThan(0));
      expect(compareVersions('2.10.0', '2.9.0'), greaterThan(0));
      expect(compareVersions('v2.0.0+2', '2.0.0'), 0);
      expect(compareVersions(' 2.1 ', '2.0.9'), greaterThan(0));
    });

    test('malformed versions are unknown, never a crash', () {
      expect(parseVersion(''), isNull);
      expect(parseVersion('abc'), isNull);
      expect(parseVersion('2..1'), isNull);
      expect(parseVersion('2.-1'), isNull);
      expect(compareVersions('2.0.0', 'soon'), isNull);
      expect(compareVersions('', '2.0.0'), isNull);
    });
  });

  group('force-update decision', () {
    test('defaults never block the current release', () {
      final decision = evaluateGate(
        currentVersion: AppConstants.appVersion,
        values: RemoteConfigValues.defaults,
      );
      expect(decision.requiresUpdate, isFalse);
      expect(decision.hasMaintenanceMessage, isFalse);
    });

    test('force_update=true blocks even on the latest version', () {
      final decision = evaluateGate(
        currentVersion: '2.0.0',
        values: _values(latest: '2.1.0', force: true),
      );
      expect(decision.requiresUpdate, isTrue);
      expect(decision.latestVersion, '2.1.0');
    });

    test('below min_supported_version blocks, at/above does not', () {
      expect(
        evaluateGate(
          currentVersion: '2.0.0',
          values: _values(min: '2.0.1'),
        ).requiresUpdate,
        isTrue,
      );
      expect(
        evaluateGate(
          currentVersion: '2.0.0',
          values: _values(min: '2.0.0'),
        ).requiresUpdate,
        isFalse,
      );
      expect(
        evaluateGate(
          currentVersion: '2.1.0',
          values: _values(min: '2.0.0'),
        ).requiresUpdate,
        isFalse,
      );
    });

    test('malformed minimum alone never forces an update', () {
      expect(
        evaluateGate(
          currentVersion: '2.0.0',
          values: _values(min: 'garbage'),
        ).requiresUpdate,
        isFalse,
      );
    });

    test('maintenance message falls back across languages', () {
      final decision = evaluateGate(
        currentVersion: '2.0.0',
        values: _values(ar: 'صيانة الليلة'),
      );
      expect(decision.hasMaintenanceMessage, isTrue);
      expect(decision.maintenanceMessageFor('ar'), 'صيانة الليلة');
      expect(decision.maintenanceMessageFor('en'), 'صيانة الليلة');
    });
  });

  group('Remote Config defaults', () {
    test('defaults map is safe and complete', () {
      final map = RemoteConfigValues.defaultsMap;
      expect(map[RemoteConfigKeys.latestVersion], AppConstants.appVersion);
      // Phase F: the minimum stays at the previous release so the
      // defaults never force an update on 2.0.0, 2.1.0 or 2.2.0.
      expect(map[RemoteConfigKeys.minSupportedVersion], '2.0.0');
      expect(map[RemoteConfigKeys.forceUpdate], isFalse);
      expect(map[RemoteConfigKeys.maintenanceMessageAr], '');
      expect(map[RemoteConfigKeys.maintenanceMessageEn], '');
    });

    test('version constant matches pubspec 2.2.0+4', () async {
      final pubspec = await File('pubspec.yaml').readAsString();
      expect(
        pubspec,
        contains(
          'version: ${AppConstants.appVersion}+${AppConstants.appBuildNumber}',
        ),
      );
      expect(AppConstants.appVersion, '2.2.0');
      expect(AppConstants.appBuildNumber, '4');
    });

    test('ar/en keys still match after phase 6 strings', () async {
      final ar = jsonDecode(
        await File('lib/core/localization/app_ar.arb').readAsString(),
      ) as Map<String, dynamic>;
      final en = jsonDecode(
        await File('lib/core/localization/app_en.arb').readAsString(),
      ) as Map<String, dynamic>;
      expect(ar.keys.toSet(), en.keys.toSet());
      expect(ar['forceUpdateTitle'], isNotEmpty);
      expect(en['forceUpdateTitle'], isNotEmpty);
    });

    test('no Sentry DSN or secret lives in the source', () async {
      final main = await File('lib/main.dart').readAsString();
      expect(main, contains("String.fromEnvironment('SENTRY_DSN')"));
      expect(main, isNot(contains('https://')));
      expect(main.toLowerCase(), isNot(contains('ingest.sentry.io')));
    });
  });

  group('startup gate UI', () {
    testWidgets('force update replaces the app (English)', (tester) async {
      final decision = evaluateGate(
        currentVersion: '2.0.0',
        values: _values(latest: '2.2.0', force: true),
      );
      await tester.pumpWidget(_harness(decision));
      await tester.pump();
      expect(find.text('HOME'), findsNothing);
      expect(find.textContaining('Time to update'), findsOneWidget);
      expect(find.textContaining('2.2.0'), findsWidgets);
    });

    testWidgets('force update replaces the app (Arabic, maintenance shown)', (
      tester,
    ) async {
      final decision = evaluateGate(
        currentVersion: '2.0.0',
        values: _values(min: '3.0.0', latest: '3.0.0', ar: 'صيانة الليلة'),
      );
      await tester.pumpWidget(_harness(decision, locale: const Locale('ar')));
      await tester.pump();
      expect(find.text('HOME'), findsNothing);
      expect(find.textContaining('وقت تحديث'), findsOneWidget);
      expect(find.text('صيانة الليلة'), findsOneWidget);
    });

    testWidgets('maintenance-only shows a dismissible dialog over the app', (
      tester,
    ) async {
      final decision = evaluateGate(
        currentVersion: '2.0.0',
        values: _values(en: 'Maintenance tonight'),
      );
      await tester.pumpWidget(_harness(decision));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('Maintenance tonight'), findsOneWidget);
      await tester.tap(find.text('Got it'));
      await tester.pumpAndSettle();
      expect(find.text('Maintenance tonight'), findsNothing);
      expect(find.text('HOME'), findsOneWidget);
    });

    testWidgets('defaults let the app straight through', (tester) async {
      final decision = evaluateGate(
        currentVersion: AppConstants.appVersion,
        values: RemoteConfigValues.defaults,
      );
      await tester.pumpWidget(_harness(decision));
      await tester.pump();
      expect(find.text('HOME'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
    });
  });
}
