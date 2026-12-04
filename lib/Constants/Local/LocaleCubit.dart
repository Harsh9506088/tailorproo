import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Core/Network/api_client.dart';
import '../../Core/Network/api_endpoints.dart';
import '../../Core/Session/SessionManager.dart';

const String _kLocaleKey = 'selected_locale';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit([super.initial = const Locale('en')]) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLocaleKey) ?? 'en';
    emit(Locale(code));
  }

  Future<void> changeLocale(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, languageCode);
    emit(Locale(languageCode));
    syncMessageLanguage();
  }

  /// Tells the server the language the owner uses, which is the language the
  /// shop's customers get WhatsApp in. Staff phones are ignored there. Quiet
  /// on failure: it's sent again at the next sign-in or switch.
  static Future<void> syncMessageLanguage() async {
    try {
      if (!await SessionManager.isLoggedIn()) return;
      final code = (await getSavedLocale()).languageCode;
      await ApiClient().put(ApiEndpoints.messageLanguage, data: {'language': code == 'hi' ? 'hi' : 'en'});
    } catch (_) {}
  }

  /// False until the person has picked a language on first launch.
  static Future<bool> hasChosenLocale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_kLocaleKey);
  }

  static Future<Locale> getSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_kLocaleKey) ?? 'en';
    return Locale(code);
  }
}