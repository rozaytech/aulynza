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
  String welcomeMessage(Object schoolName) {
    return 'Bem-Vindo à $schoolName';
  }

  @override
  String codeLabel(Object code) {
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
  String get menuGuardians => 'Encarregados';

  @override
  String get menuTeachers => 'Professores';

  @override
  String get menuClasses => 'Turmas';

  @override
  String get menuSubjects => 'Disciplinas';

  @override
  String get menuGrades => 'Notas';

  @override
  String get menuAttendance => 'Assiduidade';

  @override
  String get menuCharges => 'Cobranças';

  @override
  String get menuAnnouncements => 'Comunicados';

  @override
  String get dashboardTotalStudents => 'Total de Alunos';

  @override
  String get dashboardTotalRevenue => 'Receita Mensal';

  @override
  String get dashboardPendingFees => 'Propinas Pendentes';

  @override
  String get underConstruction => 'Módulo em Construção';

  @override
  String get trendUp => '+0% vs. Mês Anterior';

  @override
  String get studentsTitle => 'Gestão de Alunos';

  @override
  String get addStudent => 'Novo Aluno';

  @override
  String get editStudent => 'Editar Aluno';

  @override
  String get studentName => 'Nome Completo';

  @override
  String get studentBirthDate => 'Data de Nascimento';

  @override
  String get studentGender => 'Género';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Feminino';

  @override
  String get guardianName => 'Nome do Encarregado';

  @override
  String get guardianPhone => 'Contacto Telefónico';

  @override
  String get save => 'Guardar';

  @override
  String get saveChanges => 'Guardar Alterações';

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get noStudentsFound => 'Nenhum Aluno Registado.';

  @override
  String get academicYear => 'Ano Lectivo';

  @override
  String get className => 'Classe';

  @override
  String get classGroup => 'Turma';

  @override
  String get enrollmentDate => 'Data de Matrícula';

  @override
  String get colName => 'Nome';

  @override
  String get colClass => 'Classe / Turma';

  @override
  String get colYear => 'Ano Lectivo';

  @override
  String get colEnrollment => 'Matrícula';

  @override
  String get colGuardian => 'Encarregado';

  @override
  String get colActions => 'Acções';

  @override
  String get confirmDeleteTitle => 'Eliminar';

  @override
  String confirmDeleteMessage(String name) {
    return 'Tem a Certeza que Deseja Eliminar $name? Esta Acção Pode Ser Revertida Apenas por Administradores.';
  }

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get searchHint => 'Pesquisar por Nome ou Encarregado...';

  @override
  String get all => 'Todos';

  @override
  String get filterYear => 'Ano Lectivo';

  @override
  String get filterClass => 'Classe';

  @override
  String get exportBtn => 'Exportar';

  @override
  String get exportComingSoon => 'A Exportação Será Implementada em Breve.';

  @override
  String get tabGeneral => 'Dados Gerais';

  @override
  String get tabAcademic => 'Parâmetros Académicos';

  @override
  String get tabFinance => 'Parâmetros Financeiros';

  @override
  String get schoolName => 'Nome da Instituição';

  @override
  String get schoolCode => 'Sigla / Código';

  @override
  String get schoolNuit => 'NUIT';

  @override
  String get schoolAddress => 'Endereço Físico';

  @override
  String get schoolPhone => 'Contacto Telefónico';

  @override
  String get schoolEmail => 'Email';

  @override
  String get currentAcademicYear => 'Ano Lectivo Actual';

  @override
  String get currentTerm => 'Período Actual';

  @override
  String get defaultTuition => 'Propina Base (MT)';

  @override
  String get settingsSaved => 'Configurações Guardadas com Sucesso!';

  @override
  String get logoUpload => 'Carregar Logotipo';

  @override
  String get logoComingSoon =>
      'Upload de Logotipo Será Implementado na Fase de Documentos.';

  @override
  String get payFee => 'Registar Pagamento';

  @override
  String get amount => 'Valor (MT)';

  @override
  String get paymentMethod => 'Método de Pagamento';

  @override
  String get methodCash => 'Dinheiro';

  @override
  String get methodMpesa => 'M-Pesa';

  @override
  String get methodEmola => 'e-Mola';

  @override
  String get methodMkesh => 'mKesh';

  @override
  String get methodTransfer => 'Transferência';

  @override
  String get methodCard => 'Cartão Bancário';

  @override
  String get paymentReference => 'Referência / Nº Transação';

  @override
  String receiptGenerated(String number) {
    return 'Recibo Gerado: $number';
  }

  @override
  String get paymentSuccess => 'Pagamento Registado com Sucesso!';

  @override
  String get currencySymbol => 'MT';

  @override
  String get financeTitle => 'Gestão Financeira';

  @override
  String get colReceipt => 'Recibo';

  @override
  String get colStudent => 'Aluno';

  @override
  String get colDate => 'Data';

  @override
  String get colMethod => 'Método';

  @override
  String get colAmount => 'Valor';

  @override
  String get totalCollected => 'Total Recebido (Geral)';

  @override
  String get noPaymentsFound => 'Nenhum Pagamento Registado no Sistema.';

  @override
  String get guardiansTitle => 'Gestão de Encarregados';

  @override
  String get addGuardian => 'Novo Encarregado';

  @override
  String get editGuardian => 'Editar Encarregado';

  @override
  String get guardianProfession => 'Profissão';

  @override
  String get guardianAddress => 'Endereço';

  @override
  String get guardianEmail => 'Email';

  @override
  String get selectGuardian => 'Selecionar Encarregado';

  @override
  String get relationship => 'Parentesco (Pai, Mãe, Tio...)';

  @override
  String get noGuardiansFound => 'Nenhum Encarregado Registado.';

  @override
  String get printReceipt => 'Imprimir Recibo';

  @override
  String get printEnrollmentProof => 'Imprimir Comprovativo de Matrícula';

  @override
  String get newEnrollment => 'Nova Matrícula';

  @override
  String get noEnrollmentsFound => 'Nenhuma Matrícula Registada.';

  @override
  String get colMatricula => 'Nº Matrícula';

  @override
  String get printDocument => 'Imprimir Documento';

  @override
  String get selectStudent => 'Selecionar Aluno';

  @override
  String get schoolType => 'Tipo de Instituição';

  @override
  String get typeKinder => 'Centro Infantil';

  @override
  String get typePrimary => 'Ensino Primário';

  @override
  String get typeSecondary => 'Ensino Secundário (8ª - 12ª)';

  @override
  String get typeAll => 'Primário e Secundário (1ª - 12ª)';

  @override
  String get searchGuardianHint => 'Pesquisar Encarregado...';

  @override
  String get teachersTitle => 'Gestão de Professores';

  @override
  String get addTeacher => 'Novo Professor';

  @override
  String get editTeacher => 'Editar Professor';

  @override
  String get teacherName => 'Nome Completo';

  @override
  String get teacherSubject => 'Disciplina Principal';

  @override
  String get teacherPhone => 'Contacto Telefónico';

  @override
  String get teacherEmail => 'Email';

  @override
  String get noTeachersFound => 'Nenhum Professor Registado.';

  @override
  String get classesTitle => 'Gestão de Turmas';

  @override
  String get addClass => 'Nova Turma';

  @override
  String get editClass => 'Editar Turma';

  @override
  String get assignTeacher => 'Diretor de Turma';

  @override
  String get noClassesFound => 'Nenhuma Turma Registada.';

  @override
  String get quickActions => 'Acções Rápidas';

  @override
  String get version => 'Aulynza v0.1.0';

  @override
  String get subjectsTitle => 'Gestão de Disciplinas';

  @override
  String get addSubject => 'Nova Disciplina';

  @override
  String get editSubject => 'Editar Disciplina';

  @override
  String get subjectName => 'Nome da Disciplina';

  @override
  String get subjectCode => 'Código (Ex: MAT)';

  @override
  String get noSubjectsFound => 'Nenhuma Disciplina Registada.';

  @override
  String get curriculumTitle => 'Grade Curricular';

  @override
  String get close => 'Fechar';

  @override
  String get gradesTitle => 'Lançamento de Notas';

  @override
  String get selectClassAndAssessment =>
      'Selecione a Turma, a Disciplina e a Avaliação para Lançar as Notas.';

  @override
  String get attendanceTitle => 'Controlo de Assiduidade';

  @override
  String get selectClass => 'Selecionar Turma';

  @override
  String get date => 'Data';

  @override
  String get selectClassToStart =>
      'Selecione uma Turma para Iniciar a Chamada.';

  @override
  String get colStatus => 'Estado';

  @override
  String get statusPresent => 'Presente';

  @override
  String get statusAbsent => 'Falta';

  @override
  String get statusJustified => 'Justificada';

  @override
  String get chargesTitle => 'Gestão de Cobranças';

  @override
  String get generateCharges => 'Gerar Cobranças em Massa';

  @override
  String get chargeDescription => 'Descrição (Ex: Propina de Outubro)';

  @override
  String get generateBtn => 'Gerar';

  @override
  String get pendingCharges => 'Dívidas Pendentes';

  @override
  String get noPendingCharges => 'Nenhuma Dívida Pendente.';

  @override
  String get dueDate => 'Data de Vencimento';
}
