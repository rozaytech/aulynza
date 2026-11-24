import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../providers/school_provider.dart';

class Sidebar extends ConsumerWidget {
  final String location;

  const Sidebar({super.key, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final schoolAsync = ref.watch(schoolProvider);
    
    return Container(
      width: 260,
      color: isDark ? const Color(0xFF0F172A) : AppColors.primary,
      child: Column(
        children: [
          const SizedBox(height: 32),
          // Logotipo e Nome Dinâmicos
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                schoolAsync.when(
                  data: (school) {
                    if (school?.logoPath != null && school!.logoPath!.isNotEmpty) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          File(school.logoPath!),
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 32),
                        ),
                      );
                    }
                    return Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 32);
                  },
                  loading: () => Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 32),
                  error: (_, __) => Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 32),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: schoolAsync.when(
                    data: (school) => Text(
                      school?.name ?? 'Aulynza',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    loading: () => Text('Aulynza', style: TextStyle(color: isDark ? Colors.white : Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    error: (_, __) => Text('Aulynza', style: TextStyle(color: isDark ? Colors.white : Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          // Links de Navegação
          _NavItem(
            icon: Icons.dashboard,
            label: l10n.menuDashboard,
            route: '/dashboard',
            isActive: location == '/dashboard',
          ),
          _NavItem(
            icon: Icons.people,
            label: l10n.menuStudents,
            route: '/students',
            isActive: location == '/students',
          ),
          _NavItem(
            icon: Icons.assignment,
            label: l10n.menuEnrollments,
            route: '/enrollments',
            isActive: location == '/enrollments',
          ),
          _NavItem(
            icon: Icons.account_balance_wallet,
            label: l10n.menuFinance,
            route: '/finance',
            isActive: location == '/finance',
          ),
          const Spacer(),
          // Configurações e Estado
          _NavItem(
            icon: Icons.settings,
            label: l10n.menuSettings,
            route: '/settings',
            isActive: location == '/settings',
          ),
          const Divider(color: Colors.white24, height: 1),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Icon(Icons.cloud_off, color: isDark ? Colors.white54 : Colors.white70, size: 16),
                const SizedBox(width: 8),
                Text(
                  l10n.offlineMode,
                  style: TextStyle(color: isDark ? Colors.white54 : Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final bool isActive;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Material(
        color: isActive 
            ? (isDark ? AppColors.primary.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.15))
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => context.go(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isActive 
                      ? (isDark ? AppColors.accent : Colors.white) 
                      : (isDark ? Colors.white60 : Colors.white70),
                  size: 22,
                ),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive 
                        ? (isDark ? Colors.white : Colors.white) 
                        : (isDark ? Colors.white60 : Colors.white70),
                    fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}