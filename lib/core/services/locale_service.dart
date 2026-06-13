import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akenpro_cards/core/constants/app_constants.dart';

class LocaleService {
  static const supportedLocales = [
    Locale('id'),
    Locale('en'),
  ];

  Future<Locale> resolveLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConstants.localeKey);
    if (saved != null) {
      return Locale(saved);
    }
    final deviceLang = PlatformDispatcher.instance.locale.languageCode;
    if (deviceLang == 'id') return const Locale('id');
    return const Locale('en');
  }

  Future<void> setLocale(Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.localeKey, locale.languageCode);
  }

  Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.userNameKey) ?? 'Pengguna';
  }

  Future<void> setUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.userNameKey, name);
  }
}
