import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../shared/constants/motivational_quotes.dart';
import '../data/school_repository.dart';
import '../../../providers/database_provider.dart';
import '../setup_provider.dart';

class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  String _schoolType = 'all';
  bool _isLoading = false;
  
  late String _quote;

  @override
  void initState() {
    super.initState();
    _quote = MotivationalQuotes.getRandom();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final code = _codeController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('O Nome da Instituição é Obrigatório.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = SchoolRepository(db);
      await repo.createSchool(name, code, _schoolType);
      
      ref.invalidate(hasSchoolProvider);
      if (mounted) context.go('/dashboard');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao Guardar a Instituição: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF1E3A8A), Color(0xFF0F172A)],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -100, right: -100,
                    child: Container(
                      width: 400, height: 400,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.03)),
                    ),
                  ),
                  Positioned(
                    bottom: 100, left: -50,
                    child: Container(
                      width: 250, height: 250,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.accent.withValues(alpha: 0.05)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(48.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16)),
                              child: const Icon(Icons.school, size: 40, color: Colors.white),
                            ),
                            const SizedBox(width: 20),
                            const Text(
                              'Aulynza',
                              style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: 1.5),
                            ),
                          ],
                        ),
                        const SizedBox(height: 60),
                        const Text(
                          'O Futuro da\nGestão Escolar.',
                          style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w800, height: 1.1, letterSpacing: -1.5),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'Centralize Alunos, Finanças e Pedagogia numa Única Plataforma Robusta, Rápida e Offline-First.',
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 18, height: 1.5),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.white.withValues(alpha: 0.1), Colors.white.withValues(alpha: 0.05)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.format_quote, color: AppColors.accent, size: 40),
                              const SizedBox(height: 16),
                              Text(_quote, style: const TextStyle(color: Colors.white, fontSize: 18, fontStyle: FontStyle.italic, height: 1.4)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Container(
              color: AppColors.surface,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(48),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Configuração Inicial',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
                          textAlign: TextAlign.left,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Preencha os Dados da Sua Instituição para Começar a Usar o Aulynza.',
                          style: TextStyle(color: AppColors.secondary, fontSize: 15),
                        ),
                        const SizedBox(height: 40),
                        TextField(
                          controller: _nameController,
                          decoration: const InputDecoration(labelText: 'Nome da Instituição', border: OutlineInputBorder(), prefixIcon: Icon(Icons.business)),
                        ),
                        const SizedBox(height: 24),
                        TextField(
                          controller: _codeController,
                          decoration: const InputDecoration(labelText: 'Código ou Sigla (Opcional)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.tag)),
                        ),
                        const SizedBox(height: 24),
                        DropdownButtonFormField<String>(
                          initialValue: _schoolType,
                          decoration: const InputDecoration(labelText: 'Tipo de Instituição', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category)),
                          items: [
                            DropdownMenuItem(value: 'kinder', child: Text(l10n.typeKinder)),
                            DropdownMenuItem(value: 'primary', child: Text(l10n.typePrimary)),
                            DropdownMenuItem(value: 'secondary', child: Text(l10n.typeSecondary)),
                            DropdownMenuItem(value: 'all', child: Text(l10n.typeAll)),
                          ],
                          onChanged: (val) => setState(() => _schoolType = val!),
                        ),
                        const SizedBox(height: 40),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                          child: _isLoading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Text('Concluir Configuração', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}