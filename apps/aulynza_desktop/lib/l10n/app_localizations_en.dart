// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Aulynza Desk';

  @override
  String get dashboardTitle => 'Aulynza Desk - Dashboard';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String welcomeMessage(String schoolName) {
    return 'Welcome to $schoolName';
  }

  @override
  String codeLabel(String code) {
    return 'Code: $code';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get appThemeLabel => 'Application Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get regionLangSection => 'Region and Language';

  @override
  String get languageLabel => 'Language';
}
