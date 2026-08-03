import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Events ---
abstract class LanguageEvent {}

class LoadSavedLanguage extends LanguageEvent {}

class ChangeLanguage extends LanguageEvent {
  final String languageCode;
  ChangeLanguage(this.languageCode);
}

// --- States ---
class LanguageState {
  final Locale locale;
  const LanguageState(this.locale);
}

// --- Bloc ---
class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  static const _languagePrefsKey = 'selected_language';

  LanguageBloc() : super(const LanguageState(Locale('fr'))) {
    on<LoadSavedLanguage>(_onLoadSavedLanguage);
    on<ChangeLanguage>(_onChangeLanguage);
  }

  Future<void> _onLoadSavedLanguage(
    LoadSavedLanguage event,
    Emitter<LanguageState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final savedCode = prefs.getString(_languagePrefsKey);
    
    if (savedCode != null) {
      emit(LanguageState(Locale(savedCode)));
    } else {
      // Default to French
      emit(const LanguageState(Locale('fr')));
    }
  }

  Future<void> _onChangeLanguage(
    ChangeLanguage event,
    Emitter<LanguageState> emit,
  ) async {
    if (event.languageCode == state.locale.languageCode) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languagePrefsKey, event.languageCode);
    
    emit(LanguageState(Locale(event.languageCode)));
  }
}
