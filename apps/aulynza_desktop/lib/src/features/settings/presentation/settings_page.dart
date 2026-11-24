import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../setup/data/school_repository.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _nuitController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _yearController = TextEditingController();
  final _termController = TextEditingController();
  final _tuitionController = TextEditingController();

  bool _isLoading = true;
  School? _school;

  @override
  void initState() {
    super.initState();
    _loadSchoolData();
  }

  Future<void> _loadSchoolData() async {
    final db = ref.read(databaseProvider);
    final repo = SchoolRepository(db);
    final school = await repo.getSchool();
    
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
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate() || _school == null) return;

    final db = ref.read(databaseProvider);
    final repo = SchoolRepository(db);
    
    // Converter propina de MT para centavos (ex: 1500.50 MT -> 150050 centavos)
    final tuitionCents = (double.tryParse(_tuitionController.text.replaceAll(',', '.')) ?? 0 * 100).round();

    await repo.updateSchool(
      id: _school!.id,
      name: _nameController.text.trim(),
      code: _codeController.text.trim(),
      nuit: _nuitController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      currentAcademicYear: _yearController.text.trim(),
      currentTerm: _termController.text.trim(),
      defaultTuitionCents: tuitionCents,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.settingsSaved)),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _nuitController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _yearController.dispose();
    _termController.dispose();
    _tuitionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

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
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/dashboard'),
              ),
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
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Placeholder do Logo
                        Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.image_outlined, size: 48, color: AppColors.secondary),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(l10n.logoComingSoon)),
                                  );
                                },
                                child: Text(l10n.logoUpload, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                              )
                            ],
                          ),
                        ),
                        const SizedBox(width: 32),
                        Expanded(
                          child: Column(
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
                            ],
                          ),
                        ),
                      ],
                    ),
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
                    // Sistema (Tema e Idioma movidos para aqui de forma elegante)
                    Text(l10n.regionLangSection, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Card(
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
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Card(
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
                          ),
                        ),
                      ],
                    ),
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
                        Expanded(
                          child: TextFormField(
                            controller: _yearController,
                            decoration: InputDecoration(labelText: l10n.currentAcademicYear, border: const OutlineInputBorder()),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _termController,
                            decoration: InputDecoration(labelText: l10n.currentTerm, border: const OutlineInputBorder()),
                          ),
                        ),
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
                      decoration: InputDecoration(
                        labelText: l10n.defaultTuition,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.monetization_on_outlined),
                      ),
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