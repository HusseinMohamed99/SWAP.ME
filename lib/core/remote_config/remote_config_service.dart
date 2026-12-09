import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:swap_me/core/logs/app_logs.dart';
import 'package:swap_me/core/remote_config/app_version_gate.dart';

/// Reads the startup gate values from Firebase Remote Config.
///
/// Fail-open by design: defaults are installed first, the fetch has a
/// short timeout, and any failure (offline, console not published
/// yet, timeout) returns [RemoteConfigValues.defaults], which never
/// blocks the user. Startup is never held hostage by the network.
abstract final class RemoteConfigService {
  /// Hard ceiling for the whole fetch at startup.
  static const Duration fetchTimeout = Duration(seconds: 4);

  static Future<RemoteConfigValues> fetchGateValues() async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: fetchTimeout,
          // Fresh enough for a kill-switch, gentle on quota.
          minimumFetchInterval: const Duration(hours: 1),
        ),
      );
      await remoteConfig.setDefaults(RemoteConfigValues.defaultsMap);
      await remoteConfig.fetchAndActivate().timeout(fetchTimeout);
      return RemoteConfigValues(
        latestVersion: remoteConfig.getString(
          RemoteConfigKeys.latestVersion,
        ),
        minSupportedVersion: remoteConfig.getString(
          RemoteConfigKeys.minSupportedVersion,
        ),
        forceUpdate: remoteConfig.getBool(RemoteConfigKeys.forceUpdate),
        maintenanceMessageAr: remoteConfig.getString(
          RemoteConfigKeys.maintenanceMessageAr,
        ),
        maintenanceMessageEn: remoteConfig.getString(
          RemoteConfigKeys.maintenanceMessageEn,
        ),
      );
    } catch (error) {
      AppLogs.warning(
        'Remote Config fetch failed, using safe defaults: $error',
      );
      return RemoteConfigValues.defaults;
    }
  }
}
