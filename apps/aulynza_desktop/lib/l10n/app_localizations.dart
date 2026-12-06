import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt')
  ];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aulynza Desk'**
  String get appTitle;

  /// No description provided for @dashboardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Painel Principal'**
  String get dashboardTitle;

  /// No description provided for @offlineMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo Offline'**
  String get offlineMode;

  /// No description provided for @welcomeMessage.
  ///
  /// In pt, this message translates to:
  /// **'Bem-Vindo à {schoolName}'**
  String welcomeMessage(Object schoolName);

  /// No description provided for @codeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Código: {code}'**
  String codeLabel(Object code);

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @appearanceSection.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get appearanceSection;

  /// No description provided for @appThemeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Tema da Aplicação'**
  String get appThemeLabel;

  /// No description provided for @themeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @regionLangSection.
  ///
  /// In pt, this message translates to:
  /// **'Região e Idioma'**
  String get regionLangSection;

  /// No description provided for @languageLabel.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get languageLabel;

  /// No description provided for @menuDashboard.
  ///
  /// In pt, this message translates to:
  /// **'Painel Principal'**
  String get menuDashboard;

  /// No description provided for @menuStudents.
  ///
  /// In pt, this message translates to:
  /// **'Alunos'**
  String get menuStudents;

  /// No description provided for @menuEnrollments.
  ///
  /// In pt, this message translates to:
  /// **'Matrículas'**
  String get menuEnrollments;

  /// No description provided for @menuFinance.
  ///
  /// In pt, this message translates to:
  /// **'Financeiro'**
  String get menuFinance;

  /// No description provided for @menuSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get menuSettings;

  /// No description provided for @menuGuardians.
  ///
  /// In pt, this message translates to:
  /// **'Encarregados'**
  String get menuGuardians;

  /// No description provided for @menuTeachers.
  ///
  /// In pt, this message translates to:
  /// **'Professores'**
  String get menuTeachers;

  /// No description provided for @menuClasses.
  ///
  /// In pt, this message translates to:
  /// **'Turmas'**
  String get menuClasses;

  /// No description provided for @menuSubjects.
  ///
  /// In pt, this message translates to:
  /// **'Disciplinas'**
  String get menuSubjects;

  /// No description provided for @menuGrades.
  ///
  /// In pt, this message translates to:
  /// **'Notas'**
  String get menuGrades;

  /// No description provided for @menuAttendance.
  ///
  /// In pt, this message translates to:
  /// **'Assiduidade'**
  String get menuAttendance;

  /// No description provided for @menuCharges.
  ///
  /// In pt, this message translates to:
  /// **'Cobranças'**
  String get menuCharges;

  /// No description provided for @menuAnnouncements.
  ///
  /// In pt, this message translates to:
  /// **'Comunicados'**
  String get menuAnnouncements;

  /// No description provided for @dashboardTotalStudents.
  ///
  /// In pt, this message translates to:
  /// **'Total de Alunos'**
  String get dashboardTotalStudents;

  /// No description provided for @dashboardTotalRevenue.
  ///
  /// In pt, this message translates to:
  /// **'Receita Mensal'**
  String get dashboardTotalRevenue;

  /// No description provided for @dashboardPendingFees.
  ///
  /// In pt, this message translates to:
  /// **'Propinas Pendentes'**
  String get dashboardPendingFees;

  /// No description provided for @underConstruction.
  ///
  /// In pt, this message translates to:
  /// **'Módulo em Construção'**
  String get underConstruction;

  /// No description provided for @trendUp.
  ///
  /// In pt, this message translates to:
  /// **'+0% vs. Mês Anterior'**
  String get trendUp;

  /// No description provided for @studentsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão de Alunos'**
  String get studentsTitle;

  /// No description provided for @addStudent.
  ///
  /// In pt, this message translates to:
  /// **'Novo Aluno'**
  String get addStudent;

  /// No description provided for @editStudent.
  ///
  /// In pt, this message translates to:
  /// **'Editar Aluno'**
  String get editStudent;

  /// No description provided for @studentName.
  ///
  /// In pt, this message translates to:
  /// **'Nome Completo'**
  String get studentName;

  /// No description provided for @studentBirthDate.
  ///
  /// In pt, this message translates to:
  /// **'Data de Nascimento'**
  String get studentBirthDate;

  /// No description provided for @studentGender.
  ///
  /// In pt, this message translates to:
  /// **'Género'**
  String get studentGender;

  /// No description provided for @genderMale.
  ///
  /// In pt, this message translates to:
  /// **'Masculino'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In pt, this message translates to:
  /// **'Feminino'**
  String get genderFemale;

  /// No description provided for @guardianName.
  ///
  /// In pt, this message translates to:
  /// **'Nome do Encarregado'**
  String get guardianName;

  /// No description provided for @guardianPhone.
  ///
  /// In pt, this message translates to:
  /// **'Contacto Telefónico'**
  String get guardianPhone;

  /// No description provided for @save.
  ///
  /// In pt, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In pt, this message translates to:
  /// **'Guardar Alterações'**
  String get saveChanges;

  /// No description provided for @cancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @noStudentsFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Aluno Registado.'**
  String get noStudentsFound;

  /// No description provided for @academicYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano Lectivo'**
  String get academicYear;

  /// No description provided for @className.
  ///
  /// In pt, this message translates to:
  /// **'Classe'**
  String get className;

  /// No description provided for @classGroup.
  ///
  /// In pt, this message translates to:
  /// **'Turma'**
  String get classGroup;

  /// No description provided for @enrollmentDate.
  ///
  /// In pt, this message translates to:
  /// **'Data de Matrícula'**
  String get enrollmentDate;

  /// No description provided for @colName.
  ///
  /// In pt, this message translates to:
  /// **'Nome'**
  String get colName;

  /// No description provided for @colClass.
  ///
  /// In pt, this message translates to:
  /// **'Classe / Turma'**
  String get colClass;

  /// No description provided for @colYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano Lectivo'**
  String get colYear;

  /// No description provided for @colEnrollment.
  ///
  /// In pt, this message translates to:
  /// **'Matrícula'**
  String get colEnrollment;

  /// No description provided for @colGuardian.
  ///
  /// In pt, this message translates to:
  /// **'Encarregado'**
  String get colGuardian;

  /// No description provided for @colActions.
  ///
  /// In pt, this message translates to:
  /// **'Acções'**
  String get colActions;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In pt, this message translates to:
  /// **'Eliminar'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In pt, this message translates to:
  /// **'Tem a Certeza que Deseja Eliminar {name}? Esta Acção Pode Ser Revertida Apenas por Administradores.'**
  String confirmDeleteMessage(String name);

  /// No description provided for @yes.
  ///
  /// In pt, this message translates to:
  /// **'Sim'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In pt, this message translates to:
  /// **'Não'**
  String get no;

  /// No description provided for @searchHint.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar por Nome ou Encarregado...'**
  String get searchHint;

  /// No description provided for @all.
  ///
  /// In pt, this message translates to:
  /// **'Todos'**
  String get all;

  /// No description provided for @filterYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano Lectivo'**
  String get filterYear;

  /// No description provided for @filterClass.
  ///
  /// In pt, this message translates to:
  /// **'Classe'**
  String get filterClass;

  /// No description provided for @exportBtn.
  ///
  /// In pt, this message translates to:
  /// **'Exportar'**
  String get exportBtn;

  /// No description provided for @exportComingSoon.
  ///
  /// In pt, this message translates to:
  /// **'A Exportação Será Implementada em Breve.'**
  String get exportComingSoon;

  /// No description provided for @tabGeneral.
  ///
  /// In pt, this message translates to:
  /// **'Dados Gerais'**
  String get tabGeneral;

  /// No description provided for @tabAcademic.
  ///
  /// In pt, this message translates to:
  /// **'Parâmetros Académicos'**
  String get tabAcademic;

  /// No description provided for @tabFinance.
  ///
  /// In pt, this message translates to:
  /// **'Parâmetros Financeiros'**
  String get tabFinance;

  /// No description provided for @schoolName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da Instituição'**
  String get schoolName;

  /// No description provided for @schoolCode.
  ///
  /// In pt, this message translates to:
  /// **'Sigla / Código'**
  String get schoolCode;

  /// No description provided for @schoolNuit.
  ///
  /// In pt, this message translates to:
  /// **'NUIT'**
  String get schoolNuit;

  /// No description provided for @schoolAddress.
  ///
  /// In pt, this message translates to:
  /// **'Endereço Físico'**
  String get schoolAddress;

  /// No description provided for @schoolPhone.
  ///
  /// In pt, this message translates to:
  /// **'Contacto Telefónico'**
  String get schoolPhone;

  /// No description provided for @schoolEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get schoolEmail;

  /// No description provided for @currentAcademicYear.
  ///
  /// In pt, this message translates to:
  /// **'Ano Lectivo Actual'**
  String get currentAcademicYear;

  /// No description provided for @currentTerm.
  ///
  /// In pt, this message translates to:
  /// **'Período Actual'**
  String get currentTerm;

  /// No description provided for @defaultTuition.
  ///
  /// In pt, this message translates to:
  /// **'Propina Base (MT)'**
  String get defaultTuition;

  /// No description provided for @settingsSaved.
  ///
  /// In pt, this message translates to:
  /// **'Configurações Guardadas com Sucesso!'**
  String get settingsSaved;

  /// No description provided for @logoUpload.
  ///
  /// In pt, this message translates to:
  /// **'Carregar Logotipo'**
  String get logoUpload;

  /// No description provided for @logoComingSoon.
  ///
  /// In pt, this message translates to:
  /// **'Upload de Logotipo Será Implementado na Fase de Documentos.'**
  String get logoComingSoon;

  /// No description provided for @payFee.
  ///
  /// In pt, this message translates to:
  /// **'Registar Pagamento'**
  String get payFee;

  /// No description provided for @amount.
  ///
  /// In pt, this message translates to:
  /// **'Valor (MT)'**
  String get amount;

  /// No description provided for @paymentMethod.
  ///
  /// In pt, this message translates to:
  /// **'Método de Pagamento'**
  String get paymentMethod;

  /// No description provided for @methodCash.
  ///
  /// In pt, this message translates to:
  /// **'Dinheiro'**
  String get methodCash;

  /// No description provided for @methodMpesa.
  ///
  /// In pt, this message translates to:
  /// **'M-Pesa'**
  String get methodMpesa;

  /// No description provided for @methodEmola.
  ///
  /// In pt, this message translates to:
  /// **'e-Mola'**
  String get methodEmola;

  /// No description provided for @methodMkesh.
  ///
  /// In pt, this message translates to:
  /// **'mKesh'**
  String get methodMkesh;

  /// No description provided for @methodTransfer.
  ///
  /// In pt, this message translates to:
  /// **'Transferência'**
  String get methodTransfer;

  /// No description provided for @methodCard.
  ///
  /// In pt, this message translates to:
  /// **'Cartão Bancário'**
  String get methodCard;

  /// No description provided for @paymentReference.
  ///
  /// In pt, this message translates to:
  /// **'Referência / Nº Transação'**
  String get paymentReference;

  /// No description provided for @receiptGenerated.
  ///
  /// In pt, this message translates to:
  /// **'Recibo Gerado: {number}'**
  String receiptGenerated(String number);

  /// No description provided for @paymentSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Pagamento Registado com Sucesso!'**
  String get paymentSuccess;

  /// No description provided for @currencySymbol.
  ///
  /// In pt, this message translates to:
  /// **'MT'**
  String get currencySymbol;

  /// No description provided for @financeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão Financeira'**
  String get financeTitle;

  /// No description provided for @colReceipt.
  ///
  /// In pt, this message translates to:
  /// **'Recibo'**
  String get colReceipt;

  /// No description provided for @colStudent.
  ///
  /// In pt, this message translates to:
  /// **'Aluno'**
  String get colStudent;

  /// No description provided for @colDate.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get colDate;

  /// No description provided for @colMethod.
  ///
  /// In pt, this message translates to:
  /// **'Método'**
  String get colMethod;

  /// No description provided for @colAmount.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get colAmount;

  /// No description provided for @totalCollected.
  ///
  /// In pt, this message translates to:
  /// **'Total Recebido (Geral)'**
  String get totalCollected;

  /// No description provided for @noPaymentsFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Pagamento Registado no Sistema.'**
  String get noPaymentsFound;

  /// No description provided for @guardiansTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão de Encarregados'**
  String get guardiansTitle;

  /// No description provided for @addGuardian.
  ///
  /// In pt, this message translates to:
  /// **'Novo Encarregado'**
  String get addGuardian;

  /// No description provided for @editGuardian.
  ///
  /// In pt, this message translates to:
  /// **'Editar Encarregado'**
  String get editGuardian;

  /// No description provided for @guardianProfession.
  ///
  /// In pt, this message translates to:
  /// **'Profissão'**
  String get guardianProfession;

  /// No description provided for @guardianAddress.
  ///
  /// In pt, this message translates to:
  /// **'Endereço'**
  String get guardianAddress;

  /// No description provided for @guardianEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get guardianEmail;

  /// No description provided for @selectGuardian.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Encarregado'**
  String get selectGuardian;

  /// No description provided for @relationship.
  ///
  /// In pt, this message translates to:
  /// **'Parentesco (Pai, Mãe, Tio...)'**
  String get relationship;

  /// No description provided for @noGuardiansFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Encarregado Registado.'**
  String get noGuardiansFound;

  /// No description provided for @printReceipt.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir Recibo'**
  String get printReceipt;

  /// No description provided for @printEnrollmentProof.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir Comprovativo de Matrícula'**
  String get printEnrollmentProof;

  /// No description provided for @newEnrollment.
  ///
  /// In pt, this message translates to:
  /// **'Nova Matrícula'**
  String get newEnrollment;

  /// No description provided for @noEnrollmentsFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma Matrícula Registada.'**
  String get noEnrollmentsFound;

  /// No description provided for @colMatricula.
  ///
  /// In pt, this message translates to:
  /// **'Nº Matrícula'**
  String get colMatricula;

  /// No description provided for @printDocument.
  ///
  /// In pt, this message translates to:
  /// **'Imprimir Documento'**
  String get printDocument;

  /// No description provided for @selectStudent.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Aluno'**
  String get selectStudent;

  /// No description provided for @schoolType.
  ///
  /// In pt, this message translates to:
  /// **'Tipo de Instituição'**
  String get schoolType;

  /// No description provided for @typeKinder.
  ///
  /// In pt, this message translates to:
  /// **'Centro Infantil'**
  String get typeKinder;

  /// No description provided for @typePrimary.
  ///
  /// In pt, this message translates to:
  /// **'Ensino Primário'**
  String get typePrimary;

  /// No description provided for @typeSecondary.
  ///
  /// In pt, this message translates to:
  /// **'Ensino Secundário (8ª - 12ª)'**
  String get typeSecondary;

  /// No description provided for @typeAll.
  ///
  /// In pt, this message translates to:
  /// **'Primário e Secundário (1ª - 12ª)'**
  String get typeAll;

  /// No description provided for @searchGuardianHint.
  ///
  /// In pt, this message translates to:
  /// **'Pesquisar Encarregado...'**
  String get searchGuardianHint;

  /// No description provided for @teachersTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão de Professores'**
  String get teachersTitle;

  /// No description provided for @addTeacher.
  ///
  /// In pt, this message translates to:
  /// **'Novo Professor'**
  String get addTeacher;

  /// No description provided for @editTeacher.
  ///
  /// In pt, this message translates to:
  /// **'Editar Professor'**
  String get editTeacher;

  /// No description provided for @teacherName.
  ///
  /// In pt, this message translates to:
  /// **'Nome Completo'**
  String get teacherName;

  /// No description provided for @teacherSubject.
  ///
  /// In pt, this message translates to:
  /// **'Disciplina Principal'**
  String get teacherSubject;

  /// No description provided for @teacherPhone.
  ///
  /// In pt, this message translates to:
  /// **'Contacto Telefónico'**
  String get teacherPhone;

  /// No description provided for @teacherEmail.
  ///
  /// In pt, this message translates to:
  /// **'Email'**
  String get teacherEmail;

  /// No description provided for @noTeachersFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum Professor Registado.'**
  String get noTeachersFound;

  /// No description provided for @classesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão de Turmas'**
  String get classesTitle;

  /// No description provided for @addClass.
  ///
  /// In pt, this message translates to:
  /// **'Nova Turma'**
  String get addClass;

  /// No description provided for @editClass.
  ///
  /// In pt, this message translates to:
  /// **'Editar Turma'**
  String get editClass;

  /// No description provided for @assignTeacher.
  ///
  /// In pt, this message translates to:
  /// **'Diretor de Turma'**
  String get assignTeacher;

  /// No description provided for @noClassesFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma Turma Registada.'**
  String get noClassesFound;

  /// No description provided for @quickActions.
  ///
  /// In pt, this message translates to:
  /// **'Acções Rápidas'**
  String get quickActions;

  /// No description provided for @version.
  ///
  /// In pt, this message translates to:
  /// **'Aulynza v0.1.0'**
  String get version;

  /// No description provided for @subjectsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão de Disciplinas'**
  String get subjectsTitle;

  /// No description provided for @addSubject.
  ///
  /// In pt, this message translates to:
  /// **'Nova Disciplina'**
  String get addSubject;

  /// No description provided for @editSubject.
  ///
  /// In pt, this message translates to:
  /// **'Editar Disciplina'**
  String get editSubject;

  /// No description provided for @subjectName.
  ///
  /// In pt, this message translates to:
  /// **'Nome da Disciplina'**
  String get subjectName;

  /// No description provided for @subjectCode.
  ///
  /// In pt, this message translates to:
  /// **'Código (Ex: MAT)'**
  String get subjectCode;

  /// No description provided for @noSubjectsFound.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma Disciplina Registada.'**
  String get noSubjectsFound;

  /// No description provided for @curriculumTitle.
  ///
  /// In pt, this message translates to:
  /// **'Grade Curricular'**
  String get curriculumTitle;

  /// No description provided for @close.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get close;

  /// No description provided for @gradesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Lançamento de Notas'**
  String get gradesTitle;

  /// No description provided for @selectClassAndAssessment.
  ///
  /// In pt, this message translates to:
  /// **'Selecione a Turma, a Disciplina e a Avaliação para Lançar as Notas.'**
  String get selectClassAndAssessment;

  /// No description provided for @attendanceTitle.
  ///
  /// In pt, this message translates to:
  /// **'Controlo de Assiduidade'**
  String get attendanceTitle;

  /// No description provided for @selectClass.
  ///
  /// In pt, this message translates to:
  /// **'Selecionar Turma'**
  String get selectClass;

  /// No description provided for @date.
  ///
  /// In pt, this message translates to:
  /// **'Data'**
  String get date;

  /// No description provided for @selectClassToStart.
  ///
  /// In pt, this message translates to:
  /// **'Selecione uma Turma para Iniciar a Chamada.'**
  String get selectClassToStart;

  /// No description provided for @colStatus.
  ///
  /// In pt, this message translates to:
  /// **'Estado'**
  String get colStatus;

  /// No description provided for @statusPresent.
  ///
  /// In pt, this message translates to:
  /// **'Presente'**
  String get statusPresent;

  /// No description provided for @statusAbsent.
  ///
  /// In pt, this message translates to:
  /// **'Falta'**
  String get statusAbsent;

  /// No description provided for @statusJustified.
  ///
  /// In pt, this message translates to:
  /// **'Justificada'**
  String get statusJustified;

  /// No description provided for @chargesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Gestão de Cobranças'**
  String get chargesTitle;

  /// No description provided for @generateCharges.
  ///
  /// In pt, this message translates to:
  /// **'Gerar Cobranças em Massa'**
  String get generateCharges;

  /// No description provided for @chargeDescription.
  ///
  /// In pt, this message translates to:
  /// **'Descrição (Ex: Propina de Outubro)'**
  String get chargeDescription;

  /// No description provided for @generateBtn.
  ///
  /// In pt, this message translates to:
  /// **'Gerar'**
  String get generateBtn;

  /// No description provided for @pendingCharges.
  ///
  /// In pt, this message translates to:
  /// **'Dívidas Pendentes'**
  String get pendingCharges;

  /// No description provided for @noPendingCharges.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma Dívida Pendente.'**
  String get noPendingCharges;

  /// No description provided for @dueDate.
  ///
  /// In pt, this message translates to:
  /// **'Data de Vencimento'**
  String get dueDate;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
