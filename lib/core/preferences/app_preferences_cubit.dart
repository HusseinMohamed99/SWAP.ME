import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:swap_me/core/caching/caching_helper.dart';
import 'package:swap_me/core/helpers/constants/app_constants.dart';

/// Language + theme preferences, in the HayahBook preferences spirit
/// adapted to Cubit (this project's state management stays Cubit):
/// the initial state is built synchronously from already-initialized
/// cache (no loading state for theme/locale), updates are optimistic
/// and roll back when the cache write reports failure, and stored
/// values are parsed defensively.
///
/// No toggle UI exists yet (identity/UI phase); defaults preserve
/// today's behavior: Arabic, light theme.
class AppPreferencesCubit extends Cubit<AppPreferencesState> {
  AppPreferencesCubit() : super(AppPreferencesState.fromCache());

  Future<void> setLanguage(String languageCode) async {
    final previous = state;
    emit(state.copyWith(locale: Locale(languageCode)));
    final saved = await CachingHelper.saveString(
      AppConstants.languageCacheKey,
      languageCode,
    );
    if (!saved) emit(previous);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final previous = state;
    emit(state.copyWith(themeMode: mode));
    final saved = await CachingHelper.saveString(
      AppConstants.themeCacheKey,
      mode.name,
    );
    if (!saved) emit(previous);
  }
}

@immutable
class AppPreferencesState {
  const AppPreferencesState({required this.locale, required this.themeMode});

  final Locale locale;
  final ThemeMode themeMode;

  factory AppPreferencesState.fromCache() {
    final language = CachingHelper.getString(AppConstants.languageCacheKey);
    final theme = CachingHelper.getString(AppConstants.themeCacheKey);
    return AppPreferencesState(
      locale: Locale(
        language == 'en' || language == 'ar'
            ? language!
            : AppConstants.defaultLanguageCode,
      ),
      themeMode: switch (theme) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      },
    );
  }

  AppPreferencesState copyWith({Locale? locale, ThemeMode? themeMode}) {
    return AppPreferencesState(
      locale: locale ?? this.locale,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}
