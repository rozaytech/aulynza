import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/settings_provider.dart';
import '../../setup/data/school_repository.dart';
import '../../finance/data/payment_repository.dart'; // IMPORTANTE

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final repo = SchoolRepository(db);
    final paymentRepo = PaymentRepository(db); // REPOSITÓRIO FINANCEIRO
    final l10n = AppLocalizations.of(context)!;

    ref.watch(localeProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder(
            future: repo.getSchool(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) return const SizedBox();
              final school = snapshot.data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.welcomeMessage(school?.name ?? "Instituição"), style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 8),
                  Text(l10n.codeLabel(school?.code ?? "N/A"), style: const TextStyle(color: AppColors.secondary, fontSize: 15)),
                ],
              );
            },
          ),
          const SizedBox(height: 40),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            children: [
              // TOTAL DE ALUNOS
              StreamBuilder<int>(
                stream: (db.select(db.students)..where((t) => t.deletedAt.isNull())).watch().map((rows) => rows.length),
                builder: (context, snapshot) {
                  return SizedBox(
                    width: 320,
                    child: _KpiCard(
                      title: l10n.dashboardTotalStudents,
                      value: (snapshot.data ?? 0).toString(),
                      icon: Icons.people_alt_outlined,
                      color: AppColors.primary,
                      trend: l10n.trendUp,
                    ),
                  );
                },
              ),
              // RECEITA MENSAL (DINÂMICA)
              StreamBuilder<int>(
                stream: paymentRepo.watchCurrentMonthRevenue(),
                builder: (context, snapshot) {
                  final amountCents = snapshot.data ?? 0;
                  final amountStr = (amountCents / 100).toStringAsFixed(2).replaceAll('.', ',');
                  return SizedBox(
                    width: 320,
                    child: _KpiCard(
                      title: l10n.dashboardTotalRevenue,
                      value: "$amountStr ${l10n.currencySymbol}",
                      icon: Icons.account_balance_wallet_outlined,
                      color: AppColors.accent,
                      trend: l10n.trendUp,
                    ),
                  );
                },
              ),
              // PROPINAS PENDENTES (ESTÁTICO POR ENQUANTO)
              SizedBox(
                width: 320,
                child: _KpiCard(
                  title: l10n.dashboardPendingFees,
                  value: "0,00 ${l10n.currencySymbol}",
                  icon: Icons.receipt_long_outlined,
                  color: AppColors.error,
                  trend: l10n.trendUp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String trend;

  const _KpiCard({required this.title, required this.value, required this.icon, required this.color, required this.trend});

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
              Expanded(child: Text(title, style: TextStyle(color: isDark ? Colors.white70 : AppColors.secondary, fontSize: 15, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(value, style: TextStyle(color: isDark ? Colors.white : AppColors.text, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
          const SizedBox(height: 12),
          Text(trend, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}