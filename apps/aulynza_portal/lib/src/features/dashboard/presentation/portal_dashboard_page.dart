import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/portal_provider.dart';

class PortalDashboardPage extends ConsumerWidget {
  const PortalDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider);
    final dashboardData = ref.watch(dashboardDataProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.school, color: AppColors.primary),
            const SizedBox(width: 12),
            const Text('Aulynza Portal', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text)),
          ],
        ),
        actions: [
          Center(
            child: Text(
              user['name'].toString().toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text, fontSize: 13),
            ),
          ),
          const SizedBox(width: 16),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.error),
            tooltip: 'Sair',
            onPressed: () {
              ref.read(authControllerProvider).logout();
              context.go('/');
            },
          ),
          const SizedBox(width: 16),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.black12, height: 1),
        ),
      ),
      body: dashboardData.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Erro ao Carregar os Dados. Tente Novamente.', style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
        ),
        data: (data) {
          final student = data['student'];
          final averageGrade = data['averageGrade'];
          final attendanceRate = data['attendanceRate'];

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // BANNER COMPACTO
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Olá, ${user['name']}', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            const Text(
                              'Bem-Vindo ao Seu Painel Exclusivo. Acompanhe o Desenvolvimento Escolar do Seu Educando de Forma Rápida e Segura.',
                              style: TextStyle(color: Colors.white70, fontSize: 15, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 32),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white24)),
                        child: const Icon(Icons.assignment_ind, color: Colors.white, size: 48),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                
                Text('Resumo Rápido', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, color: AppColors.text, fontWeight: FontWeight.w800)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _QuickSummaryCard(title: 'Média Geral', value: '$averageGrade Valores', icon: Icons.stars, color: AppColors.accent)),
                    const SizedBox(width: 24),
                    Expanded(child: _QuickSummaryCard(title: 'Assiduidade', value: '$attendanceRate% Presenças', icon: Icons.fact_check, color: AppColors.primary)),
                    const SizedBox(width: 24),
                    Expanded(child: _QuickSummaryCard(title: 'Educando', value: student != null ? student['name'] : 'Sem Aluno', subtitle: student != null ? student['class_name'] : '', icon: Icons.person, color: Colors.orange)),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                Text('O Que Deseja Consultar Hoje?', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 22, color: AppColors.text, fontWeight: FontWeight.w800)),
                const SizedBox(height: 24),
                
                // CARTÕES (AGORA COM 4 ITENS)
                LayoutBuilder(builder: (context, constraints) {
                  int columns = constraints.maxWidth > 1000 ? 4 : (constraints.maxWidth > 700 ? 2 : 1);
                  
                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 24,
                    childAspectRatio: columns == 4 ? 2.2 : 2.5,
                    children: [
                      _PortalCard(title: 'Notas e Avaliações', subtitle: 'Consulte as notas detalhadas.', icon: Icons.grade, color: AppColors.primary, onTap: () => context.push('/grades')),
                      _PortalCard(title: 'Assiduidade', subtitle: 'Veja o registo de faltas.', icon: Icons.calendar_month, color: AppColors.accent, onTap: () => context.push('/attendance')),
                      _PortalCard(title: 'Financeiro', subtitle: 'Aceda a extratos e recibos.', icon: Icons.receipt_long, color: Colors.orange, onTap: () => context.push('/finance')),
                      _PortalCard(title: 'Comunicados', subtitle: 'Avisos e notícias da escola.', icon: Icons.campaign, color: Colors.purple, onTap: () => context.push('/announcements')), // NOVO CARD
                    ],
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _QuickSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const _QuickSummaryCard({required this.title, required this.value, this.subtitle, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.black12)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.secondary, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(color: AppColors.text, fontSize: 18, fontWeight: FontWeight.bold)),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(subtitle!, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PortalCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _PortalCard({required this.title, required this.subtitle, required this.icon, required this.color, required this.onTap});

  @override
  State<_PortalCard> createState() => _PortalCardState();
}

class _PortalCardState extends State<_PortalCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _isHovered ? widget.color : Colors.black12, width: _isHovered ? 2 : 1),
            boxShadow: [
              BoxShadow(
                color: _isHovered ? widget.color.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.02),
                blurRadius: _isHovered ? 20 : 10,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(widget.icon, color: widget.color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(widget.title, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(widget.subtitle, style: const TextStyle(color: AppColors.secondary, fontSize: 12)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: _isHovered ? widget.color : Colors.black26, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}