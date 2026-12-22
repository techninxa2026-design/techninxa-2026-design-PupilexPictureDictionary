import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'generated/app_localizations.dart';

/// Match the standalone Material widget package used by the app.
const pupilexLocalizationDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

class UiLocaleController extends ChangeNotifier {
  static const preferenceKey='pupilex.v3.uiLocale';
  static const supported=['en','bn','es'];
  Locale _locale;
  bool _saving=false;
  UiLocaleController([String initial='en']):_locale=Locale(supported.contains(initial)?initial:'en');
  Locale get locale=>_locale;
  bool get saving=>_saving;

  static Future<String> load() async {
    final prefs=await SharedPreferences.getInstance();
    return prefs.getString(preferenceKey)??prefs.getString('pupilex.v3.course.uiLocale')??'en';
  }

  Future<bool> choose(String code) async {
    if(!supported.contains(code)||_saving) return false;
    if(code==_locale.languageCode) return true;
    _saving=true;
    notifyListeners();
    try {
      final prefs=await SharedPreferences.getInstance();
      if(!await prefs.setString(preferenceKey,code)) return false;
      _locale=Locale(code);
      return true;
    } catch (_) { return false; }
    finally { _saving=false;notifyListeners(); }
  }
}
