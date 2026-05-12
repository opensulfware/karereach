import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Locale provider for language switching
class LocaleNotifier extends StateNotifier<Locale?> {
  LocaleNotifier() : super(null) {
    _loadSavedLocale();
  }

  final _storage = const FlutterSecureStorage();
  static const _keyLocale = 'app_locale';

  /// Load saved locale from storage
  Future<void> _loadSavedLocale() async {
    final savedLocale = await _storage.read(key: _keyLocale);
    if (savedLocale != null) {
      state = Locale(savedLocale);
    }
  }

  /// Change app locale
  Future<void> setLocale(Locale locale) async {
    state = locale;
    await _storage.write(key: _keyLocale, value: locale.languageCode);
  }

  /// Reset to system locale
  Future<void> resetToSystem() async {
    state = null;
    await _storage.delete(key: _keyLocale);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale?>((ref) {
  return LocaleNotifier();
});
