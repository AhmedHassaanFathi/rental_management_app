import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState(
    themeMode: ThemeMode.light,
    locale: Locale('ar', 'EG'),
  ));

  void toggleTheme() {
    final newThemeMode = state.themeMode == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    emit(state.copyWith(themeMode: newThemeMode));
  }

  void toggleLanguage() {
    final newLocale = state.locale.languageCode == 'ar'
        ? const Locale('en', 'US')
        : const Locale('ar', 'EG');
    emit(state.copyWith(locale: newLocale));
  }
}
