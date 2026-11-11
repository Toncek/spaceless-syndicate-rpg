import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kLanguageKey = 'app_language';

class AppLanguageNotifier extends Notifier<String> {
  bool _explicitlySet = false;

  @override
  String build() {
    _explicitlySet = false;
    _loadLanguage();
    return 'en'; // Default language, will be updated asynchronously
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (_explicitlySet) return;
    final lang = prefs.getString(_kLanguageKey) ?? 'en';
    state = lang;
  }

  Future<void> setLanguage(String lang) async {
    if (lang != 'en' && lang != 'sk') return;
    _explicitlySet = true;
    state = lang;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguageKey, lang);
  }

  Future<void> toggleLanguage() async {
    final newLang = state == 'en' ? 'sk' : 'en';
    await setLanguage(newLang);
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, String>(() {
  return AppLanguageNotifier();
});
