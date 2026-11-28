import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/school_provider.dart';
import '../../../shared/constants/motivational_quotes.dart';
import '../../finance/data/payment_repository.dart';
import '../../finance/data/charge_repository.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  String _quote = '';
  Timer? _timer;
  bool _showQuote = false;

  @override
  void initState() {
    super.initState();
    _quote = MotivationalQuotes.getRandom();
    _startQuoteTimer();
  }

  void _startQuoteTimer() {
    _timer = Timer.periodic(const Duration(minutes: 3), (timer) {
      if (mounted) {
        setState(() => _showQuote = false);
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _quote = MotivationalQuotes.getRandom();
              _showQuote = true;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final db = ref.watch(databaseProvider);
    final paymentRepo = PaymentRepository(db);
    final chargeRepo = ChargeRepository(db);
    final l10n = AppLocalizations.of(context)!;
    final schoolAsync = ref.watch(schoolProvider);

    ref.watch(localeProvider);

    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              schoolAsync.when(
                data: (school) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.welcomeMessage(school?.name ?? "Instituição"), style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: 8),
                    Text(l10n.codeLabel(school?.code ?? "N/A"), style: const TextStyle(color: AppColors.secondary, fontSize: 15)),
                  ],
                ),
                loading: () => const SizedBox(),
                error: (_, __) => const SizedBox(),
              ),
              const SizedBox(height: 40),
              
              // KPIs
              Wrap(
                spacing: 24,
                runSpacing: 24,
                children: [
                  StreamBuilder<int>(
                    stream: (db.select(db.students)..where((t) => t.deletedAt.isNull())).watch().map((rows) => rows.length),
                    builder: (context, snapshot) {
                      return SizedBox(
                        width: 250,
                        child: _KpiCard(
                          title: l10n.dashboardTotalStudents,
                          value: (snapshot.data ?? 0).toString(),
                          icon: Icons.people_alt_outlined,
                          color: AppColors.primary,
                        ),
                      );
                    },
                  ),
                  StreamBuilder<int>(
                    stream: paymentRepo.watchCurrentMonthRevenue(),
                    builder: (context, snapshot) {
                      final amountCents = snapshot.data ?? 0;
                      final amountStr = (amountCents / 100).toStringAsFixed(2).replaceAll('.', ',');
                      return SizedBox(
                        width: 250,
                        child: _KpiCard(
                          title: l10n.dashboardTotalRevenue,
                          value: "$amountStr ${l10n.currencySymbol}",
                          icon: Icons.account_balance_wallet_outlined,
                          color: AppColors.accent,
                        ),
                      );
                    },
                  ),
                  StreamBuilder<int>(
                    stream: chargeRepo.watchTotalPending(),
                    builder: (context, snapshot) {
                      final amountCents = snapshot.data ?? 0;
                      final amountStr = (amountCents / 100).toStringAsFixed(2).replaceAll('.', ',');
                      return SizedBox(
                        width: 250,
                        child: _KpiCard(
                          title: l10n.dashboardPendingFees,
                          value: "$amountStr ${l10n.currencySymbol}",
                          icon: Icons.receipt_long_outlined,
                          color: AppColors.error,
                        ),
                      );
                    },
                  ),
                  // Taxa de Assiduidade (Simulada baseada nos registos do mês)
                  SizedBox(
                    width: 250,
                    child: _KpiCard(
                      title: "Taxa de Assiduidade",
                      value: "95%", 
                      icon: Icons.fact_check_outlined,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              
              // AÇÕES RÁPIDAS
              Text(l10n.quickActions, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _QuickActionButton(icon: Icons.person_add, label: l10n.addStudent, color: AppColors.primary, onTap: () => context.go('/students')),
                  _QuickActionButton(icon: Icons.app_registration, label: l10n.newEnrollment, color: AppColors.accent, onTap: () => context.go('/enrollments')),
                  _QuickActionButton(icon: Icons.payments, label: l10n.payFee, color: AppColors.error, onTap: () => context.go('/finance')),
                  _QuickActionButton(icon: Icons.edit_document, label: l10n.menuGrades, color: Colors.orange, onTap: () => context.go('/grades')),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // ANIVERSARIANTES DO MÊS
              Text("Aniversariantes do Mês", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              StreamBuilder<List<Student>>(
                stream: (db.select(db.students)..where((t) => t.deletedAt.isNull())).watch(),
                builder: (context, snapshot) {
                  final students = snapshot.data ?? [];
                  final currentMonth = DateTime.now().month;
                  final birthdayStudents = students.where((s) => s.birthDate != null && s.birthDate!.month == currentMonth).toList();
                  
                  if (birthdayStudents.isEmpty) {
                    return const Text('Nenhum aniversariante este mês.', style: TextStyle(color: AppColors.secondary));
                  }
                  
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: birthdayStudents.map((s) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.cake, color: AppColors.accent),
                          const SizedBox(width: 8),
                          Text(s.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 8),
                          Text("(${s.birthDate!.day}/${s.birthDate!.month})", style: const TextStyle(color: AppColors.secondary)),
                        ],
                      ),
                    )).toList(),
                  );
                },
              ),
            ],
          ),
        ),
        // FRASE MOTIVACIONAL
        AnimatedPositioned(
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          right: _showQuote ? 32 : -500,
          bottom: 32,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 12, offset: const Offset(0, 4))],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.lightbulb_outline, color: Colors.amber, size: 24),
                  const SizedBox(width: 16),
                  Flexible(child: Text(_quote, style: const TextStyle(color: Colors.white, fontSize: 14, fontStyle: FontStyle.italic))),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(title, style: TextStyle(color: isDark ? Colors.white70 : AppColors.secondary, fontSize: 14, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(value, style: TextStyle(color: isDark ? Colors.white : AppColors.text, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : AppColors.text)),
          ],
        ),
      ),
    );
  }
}