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
  String get dashboardTitle => 'Dashboard';

  @override
  String get offlineMode => 'Offline Mode';

  @override
  String welcomeMessage(Object schoolName) {
    return 'Welcome to $schoolName';
  }

  @override
  String codeLabel(Object code) {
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

  @override
  String get menuDashboard => 'Dashboard';

  @override
  String get menuStudents => 'Students';

  @override
  String get menuEnrollments => 'Enrollments';

  @override
  String get menuFinance => 'Finance';

  @override
  String get menuSettings => 'Settings';

  @override
  String get menuGuardians => 'Guardians';

  @override
  String get menuTeachers => 'Teachers';

  @override
  String get menuClasses => 'Classes';

  @override
  String get menuSubjects => 'Subjects';

  @override
  String get menuGrades => 'Grades';

  @override
  String get menuAttendance => 'Attendance';

  @override
  String get menuCharges => 'Charges';

  @override
  String get menuAnnouncements => 'Announcements';

  @override
  String get dashboardTotalStudents => 'Total Students';

  @override
  String get dashboardTotalRevenue => 'Monthly Revenue';

  @override
  String get dashboardPendingFees => 'Pending Fees';

  @override
  String get underConstruction => 'Module Under Construction';

  @override
  String get trendUp => '+0% vs. Last Month';

  @override
  String get studentsTitle => 'Student Management';

  @override
  String get addStudent => 'New Student';

  @override
  String get editStudent => 'Edit Student';

  @override
  String get studentName => 'Full Name';

  @override
  String get studentBirthDate => 'Date of Birth';

  @override
  String get studentGender => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get guardianName => 'Guardian Name';

  @override
  String get guardianPhone => 'Phone Number';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get noStudentsFound => 'No Students Registered.';

  @override
  String get academicYear => 'Academic Year';

  @override
  String get className => 'Class';

  @override
  String get classGroup => 'Group';

  @override
  String get enrollmentDate => 'Enrollment Date';

  @override
  String get colName => 'Name';

  @override
  String get colClass => 'Class / Group';

  @override
  String get colYear => 'Academic Year';

  @override
  String get colEnrollment => 'Enrollment';

  @override
  String get colGuardian => 'Guardian';

  @override
  String get colActions => 'Actions';

  @override
  String get confirmDeleteTitle => 'Delete';

  @override
  String confirmDeleteMessage(String name) {
    return 'Are you Sure you Want to Delete $name? This Action Can Only be Undone by Administrators.';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get searchHint => 'Search by Name or Guardian...';

  @override
  String get all => 'All';

  @override
  String get filterYear => 'Academic Year';

  @override
  String get filterClass => 'Class';

  @override
  String get exportBtn => 'Export';

  @override
  String get exportComingSoon => 'Export Will be Implemented Soon.';

  @override
  String get tabGeneral => 'General Data';

  @override
  String get tabAcademic => 'Academic Parameters';

  @override
  String get tabFinance => 'Financial Parameters';

  @override
  String get schoolName => 'Institution Name';

  @override
  String get schoolCode => 'Acronym / Code';

  @override
  String get schoolNuit => 'NUIT (Tax ID)';

  @override
  String get schoolAddress => 'Physical Address';

  @override
  String get schoolPhone => 'Phone Number';

  @override
  String get schoolEmail => 'Email';

  @override
  String get currentAcademicYear => 'Current Academic Year';

  @override
  String get currentTerm => 'Current Term';

  @override
  String get defaultTuition => 'Base Tuition (MT)';

  @override
  String get settingsSaved => 'Settings Saved Successfully!';

  @override
  String get logoUpload => 'Upload Logo';

  @override
  String get logoComingSoon =>
      'Logo Upload Will be Implemented in the Documents Phase.';

  @override
  String get payFee => 'Record Payment';

  @override
  String get amount => 'Amount (MT)';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodMpesa => 'M-Pesa';

  @override
  String get methodEmola => 'e-Mola';

  @override
  String get methodMkesh => 'mKesh';

  @override
  String get methodTransfer => 'Bank Transfer';

  @override
  String get methodCard => 'Bank Card';

  @override
  String get paymentReference => 'Reference / Transaction ID';

  @override
  String receiptGenerated(String number) {
    return 'Receipt Generated: $number';
  }

  @override
  String get paymentSuccess => 'Payment Recorded Successfully!';

  @override
  String get currencySymbol => 'MT';

  @override
  String get financeTitle => 'Financial Management';

  @override
  String get colReceipt => 'Receipt';

  @override
  String get colStudent => 'Student';

  @override
  String get colDate => 'Date';

  @override
  String get colMethod => 'Method';

  @override
  String get colAmount => 'Amount';

  @override
  String get totalCollected => 'Total Collected (All Time)';

  @override
  String get noPaymentsFound => 'No Payments Recorded in the System.';

  @override
  String get guardiansTitle => 'Guardian Management';

  @override
  String get addGuardian => 'New Guardian';

  @override
  String get editGuardian => 'Edit Guardian';

  @override
  String get guardianProfession => 'Profession';

  @override
  String get guardianAddress => 'Address';

  @override
  String get guardianEmail => 'Email';

  @override
  String get selectGuardian => 'Select Guardian';

  @override
  String get relationship => 'Relationship (Father, Mother...)';

  @override
  String get noGuardiansFound => 'No Guardians Registered.';

  @override
  String get printReceipt => 'Print Receipt';

  @override
  String get printEnrollmentProof => 'Print Enrollment Proof';

  @override
  String get newEnrollment => 'New Enrollment';

  @override
  String get noEnrollmentsFound => 'No Enrollments Registered.';

  @override
  String get colMatricula => 'Enrollment No.';

  @override
  String get printDocument => 'Print Document';

  @override
  String get selectStudent => 'Select Student';

  @override
  String get schoolType => 'Institution Type';

  @override
  String get typeKinder => 'Kindergarten';

  @override
  String get typePrimary => 'Primary School';

  @override
  String get typeSecondary => 'Secondary School (8th - 12th)';

  @override
  String get typeAll => 'Primary and Secondary (1st - 12th)';

  @override
  String get searchGuardianHint => 'Search Guardian...';

  @override
  String get teachersTitle => 'Teacher Management';

  @override
  String get addTeacher => 'New Teacher';

  @override
  String get editTeacher => 'Edit Teacher';

  @override
  String get teacherName => 'Full Name';

  @override
  String get teacherSubject => 'Main Subject';

  @override
  String get teacherPhone => 'Phone Number';

  @override
  String get teacherEmail => 'Email';

  @override
  String get noTeachersFound => 'No Teachers Registered.';

  @override
  String get classesTitle => 'Class Management';

  @override
  String get addClass => 'New Class';

  @override
  String get editClass => 'Edit Class';

  @override
  String get assignTeacher => 'Class Teacher';

  @override
  String get noClassesFound => 'No Classes Registered.';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get version => 'Aulynza v0.1.0';

  @override
  String get subjectsTitle => 'Subject Management';

  @override
  String get addSubject => 'New Subject';

  @override
  String get editSubject => 'Edit Subject';

  @override
  String get subjectName => 'Subject Name';

  @override
  String get subjectCode => 'Code (e.g. MAT)';

  @override
  String get noSubjectsFound => 'No Subjects Registered.';

  @override
  String get curriculumTitle => 'Curriculum';

  @override
  String get close => 'Close';

  @override
  String get gradesTitle => 'Grade Entry';

  @override
  String get selectClassAndAssessment =>
      'Select the Class, Subject, and Assessment to Enter Grades.';

  @override
  String get attendanceTitle => 'Attendance Control';

  @override
  String get selectClass => 'Select Class';

  @override
  String get date => 'Date';

  @override
  String get selectClassToStart => 'Select a Class to Start the Roll Call.';

  @override
  String get colStatus => 'Status';

  @override
  String get statusPresent => 'Present';

  @override
  String get statusAbsent => 'Absent';

  @override
  String get statusJustified => 'Justified';

  @override
  String get chargesTitle => 'Charge Management';

  @override
  String get generateCharges => 'Generate Bulk Charges';

  @override
  String get chargeDescription => 'Description (e.g., October Tuition)';

  @override
  String get generateBtn => 'Generate';

  @override
  String get pendingCharges => 'Pending Charges';

  @override
  String get noPendingCharges => 'No Pending Charges.';

  @override
  String get dueDate => 'Due Date';
}
