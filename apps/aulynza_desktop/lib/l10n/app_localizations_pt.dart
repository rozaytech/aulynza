// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Aulynza Desk';

  @override
  String get dashboardTitle => 'Painel Principal';

  @override
  String get offlineMode => 'Modo Offline';

  @override
  String welcomeMessage(String schoolName) {
    return 'Bem-vindo à $schoolName';
  }

  @override
  String codeLabel(String code) {
    return 'Código: $code';
  }

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get appearanceSection => 'Aparência';

  @override
  String get appThemeLabel => 'Tema da Aplicação';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get regionLangSection => 'Região e Idioma';

  @override
  String get languageLabel => 'Idioma';

  @override
  String get menuDashboard => 'Painel Principal';

  @override
  String get menuStudents => 'Alunos';

  @override
  String get menuEnrollments => 'Matrículas';

  @override
  String get menuFinance => 'Financeiro';

  @override
  String get menuSettings => 'Configurações';

  @override
  String get dashboardTotalStudents => 'Total de Alunos';

  @override
  String get dashboardTotalRevenue => 'Receita Mensal';

  @override
  String get dashboardPendingFees => 'Propinas Pendentes';

  @override
  String get underConstruction => 'Módulo em Construção';

  @override
  String get trendUp => '+0% vs. mês anterior';
}
