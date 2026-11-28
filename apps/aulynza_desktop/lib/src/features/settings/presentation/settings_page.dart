import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:drift/drift.dart' show Value;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/school_provider.dart';
import '../../setup/data/school_repository.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _nuitController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _yearController = TextEditingController();
  final _termController = TextEditingController();
  final _tuitionController = TextEditingController();
  
  String? _schoolType;

  bool _isLoading = true;
  School? _school;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSchoolData();
    });
  }

  Future<void> _loadSchoolData() async {
    final school = await ref.read(schoolProvider.future);
    
    if (school != null) {
      _school = school;
      _nameController.text = school.name;
      _codeController.text = school.code ?? '';
      _nuitController.text = school.nuit ?? '';
      _addressController.text = school.address ?? '';
      _phoneController.text = school.phone ?? '';
      _emailController.text = school.email ?? '';
      _yearController.text = school.currentAcademicYear ?? DateTime.now().year.toString();
      _termController.text = school.currentTerm ?? '1º Trimestre';
      _tuitionController.text = (school.defaultTuitionCents / 100).toStringAsFixed(2);
      _schoolType = school.schoolType ?? 'all';
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _pickLogo() async {
    if (_school == null) return;

    const typeGroup = XTypeGroup(label: 'Imagens', extensions: ['jpg', 'jpeg', 'png']);
    final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);

    if (file != null && file.path.isNotEmpty) {
      final sourceFile = File(file.path);
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'logo_${DateTime.now().millisecondsSinceEpoch}${p.extension(sourceFile.path)}';
      final destFile = File(p.join(appDir.path, fileName));
      
      await sourceFile.copy(destFile.path);

      if (_school!.logoPath != null && _school!.logoPath!.isNotEmpty) {
        final oldFile = File(_school!.logoPath!);
        if (await oldFile.exists()) {
          try { await oldFile.delete(); } catch (_) {}
        }
      }

      final db = ref.read(databaseProvider);
      final repo = SchoolRepository(db);
      await repo.updateLogo(_school!.id, destFile.path);

      ref.invalidate(schoolProvider);

      setState(() {
        _school = _school!.copyWith(logoPath: Value(destFile.path));
      });
    }
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate() || _school == null) return;

    final db = ref.read(databaseProvider);
    final repo = SchoolRepository(db);
    
    final tuitionCents = (double.tryParse(_tuitionController.text.replaceAll(',', '.')) ?? 0 * 100).round();

    await repo.updateSchool(
      id: _school!.id,
      name: _nameController.text.trim(),
      code: _codeController.text.trim(),
      schoolType: _schoolType,
      nuit: _nuitController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      currentAcademicYear: _yearController.text.trim(),
      currentTerm: _termController.text.trim(),
      defaultTuitionCents: tuitionCents,
    );

    ref.invalidate(schoolProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.settingsSaved)),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose(); _codeController.dispose(); _nuitController.dispose(); _addressController.dispose(); _phoneController.dispose(); _emailController.dispose(); _yearController.dispose(); _termController.dispose(); _tuitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/dashboard')),
              const SizedBox(width: 8),
              Text(l10n.settingsTitle, style: Theme.of(context).textTheme.headlineMedium),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 32.0),
              child: ElevatedButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save),
                label: Text(l10n.saveChanges),
              ),
            ),
          ],
          bottom: TabBar(
            labelColor: isDark ? Colors.white : AppColors.primary,
            unselectedLabelColor: AppColors.secondary,
            indicatorColor: AppColors.primary,
            tabs: [
              Tab(text: l10n.tabGeneral),
              Tab(text: l10n.tabAcademic),
              Tab(text: l10n.tabFinance),
            ],
          ),
        ),
        body: Form(
          key: _formKey,
          child: TabBarView(
            children: [
              // TAB 1: DADOS GERAIS
              SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LayoutBuilder(builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 700;
                      final logoWidget = InkWell(
                        onTap: _pickLogo,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 150, height: 150,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                          ),
                          child: _school?.logoPath != null && _school!.logoPath!.isNotEmpty
                              ? ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.file(File(_school!.logoPath!), fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 48, color: AppColors.secondary)))
                              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  const Icon(Icons.image_outlined, size: 48, color: AppColors.secondary),
                                  const SizedBox(height: 8),
                                  Text(l10n.logoUpload, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.secondary)),
                                ]),
                        ),
                      );

                      final fieldsWidget = Column(
                        children: [
                          TextFormField(
                            controller: _nameController,
                            decoration: InputDecoration(labelText: l10n.schoolName, border: const OutlineInputBorder()),
                            validator: (v) => v!.isEmpty ? 'Obrigatório' : null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: TextFormField(controller: _codeController, decoration: InputDecoration(labelText: l10n.schoolCode, border: const OutlineInputBorder()))),
                              const SizedBox(width: 16),
                              Expanded(child: TextFormField(controller: _nuitController, decoration: InputDecoration(labelText: l10n.schoolNuit, border: const OutlineInputBorder()))),
                            ],
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: _schoolType,
                            decoration: InputDecoration(labelText: l10n.schoolType, border: const OutlineInputBorder()),
                            items: [
                              DropdownMenuItem(value: 'kinder', child: Text(l10n.typeKinder)),
                              DropdownMenuItem(value: 'primary', child: Text(l10n.typePrimary)),
                              DropdownMenuItem(value: 'secondary', child: Text(l10n.typeSecondary)),
                              DropdownMenuItem(value: 'all', child: Text(l10n.typeAll)),
                            ],
                            onChanged: (val) => setState(() => _schoolType = val),
                          ),
                        ],
                      );

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            logoWidget,
                            const SizedBox(width: 32),
                            Expanded(child: fieldsWidget),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            Center(child: logoWidget),
                            const SizedBox(height: 24),
                            fieldsWidget,
                          ],
                        );
                      }
                    }),
                    const SizedBox(height: 24),
                    TextFormField(controller: _addressController, decoration: InputDecoration(labelText: l10n.schoolAddress, border: const OutlineInputBorder())),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: TextFormField(controller: _phoneController, decoration: InputDecoration(labelText: l10n.schoolPhone, border: const OutlineInputBorder()))),
                        const SizedBox(width: 16),
                        Expanded(child: TextFormField(controller: _emailController, decoration: InputDecoration(labelText: l10n.schoolEmail, border: const OutlineInputBorder()))),
                      ],
                    ),
                    const SizedBox(height: 48),
                    const Divider(),
                    const SizedBox(height: 24),
                    Text(l10n.regionLangSection, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    LayoutBuilder(builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 750;
                      final themeCard = Card(
                        child: ListTile(
                          leading: const Icon(Icons.color_lens),
                          title: Text(l10n.appThemeLabel),
                          trailing: DropdownButton<ThemeMode>(
                            value: themeMode,
                            underline: const SizedBox(),
                            items: [
                              DropdownMenuItem(value: ThemeMode.light, child: Text(l10n.themeLight)),
                              DropdownMenuItem(value: ThemeMode.dark, child: Text(l10n.themeDark)),
                              DropdownMenuItem(value: ThemeMode.system, child: Text(l10n.themeSystem)),
                            ],
                            onChanged: (val) => ref.read(themeModeProvider.notifier).state = val!,
                          ),
                        ),
                      );
                      final langCard = Card(
                        child: ListTile(
                          leading: const Icon(Icons.language),
                          title: Text(l10n.languageLabel),
                          trailing: DropdownButton<Locale>(
                            value: locale,
                            underline: const SizedBox(),
                            items: const [
                              DropdownMenuItem(value: Locale('pt', 'MZ'), child: Text('Português')),
                              DropdownMenuItem(value: Locale('en', 'US'), child: Text('English')),
                            ],
                            onChanged: (val) => ref.read(localeProvider.notifier).state = val!,
                          ),
                        ),
                      );

                      if (isWide) {
                        return Row(
                          children: [
                            Expanded(child: themeCard),
                            const SizedBox(width: 16),
                            Expanded(child: langCard),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            themeCard,
                            const SizedBox(height: 16),
                            langCard,
                          ],
                        );
                      }
                    }),
                  ],
                ),
              ),

              // TAB 2: ACADÉMICO
              SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.tabAcademic, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: TextFormField(controller: _yearController, decoration: InputDecoration(labelText: l10n.currentAcademicYear, border: const OutlineInputBorder()))),
                        const SizedBox(width: 16),
                        Expanded(child: TextFormField(controller: _termController, decoration: InputDecoration(labelText: l10n.currentTerm, border: const OutlineInputBorder()))),
                      ],
                    ),
                  ],
                ),
              ),

              // TAB 3: FINANCEIRO
              SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.tabFinance, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _tuitionController,
                      decoration: InputDecoration(labelText: l10n.defaultTuition, border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.monetization_on_outlined)),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}