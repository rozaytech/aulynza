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
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  isDark ? const Color(0xFF1E293B) : AppColors.primaryDark,
                  isDark ? const Color(0xFF0F172A) : AppColors.primary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1))),
            ),
            child: Row(
              children: [
                schoolAsync.when(
                  data: (school) {
                    if (school?.logoPath != null && school!.logoPath!.isNotEmpty) {
                      return ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(school.logoPath!), width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 40)));
                    }
                    return Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 40);
                  },
                  loading: () => Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 40),
                  error: (_, __) => Icon(Icons.school, color: isDark ? AppColors.accent : Colors.white, size: 40),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: schoolAsync.when(
                    data: (school) => Text(school?.name ?? 'Aulynza', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 0.5), maxLines: 2, overflow: TextOverflow.ellipsis),
                    loading: () => const Text('Aulynza', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    error: (_, __) => const Text('Aulynza', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _NavItem(icon: Icons.dashboard_rounded, label: l10n.menuDashboard, route: '/dashboard', isActive: location == '/dashboard'),
                  _NavItem(icon: Icons.people_alt_rounded, label: l10n.menuStudents, route: '/students', isActive: location == '/students'),
                  _NavItem(icon: Icons.family_restroom_rounded, label: l10n.menuGuardians, route: '/guardians', isActive: location == '/guardians'),
                  _NavItem(icon: Icons.app_registration_rounded, label: l10n.menuEnrollments, route: '/enrollments', isActive: location == '/enrollments'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
                  ),
                  _NavItem(icon: Icons.school_rounded, label: l10n.menuClasses, route: '/classes', isActive: location == '/classes'),
                  _NavItem(icon: Icons.person_rounded, label: l10n.menuTeachers, route: '/teachers', isActive: location == '/teachers'),
                  _NavItem(icon: Icons.menu_book_rounded, label: l10n.menuSubjects, route: '/subjects', isActive: location == '/subjects'),
                  _NavItem(icon: Icons.edit_document, label: l10n.menuGrades, route: '/grades', isActive: location == '/grades'),
                  _NavItem(icon: Icons.fact_check_rounded, label: l10n.menuAttendance, route: '/attendance', isActive: location == '/attendance'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
                  ),
                  _NavItem(icon: Icons.account_balance_wallet_rounded, label: l10n.menuFinance, route: '/finance', isActive: location == '/finance'),
                  _NavItem(icon: Icons.playlist_add_check, label: l10n.menuCharges, route: '/charges', isActive: location == '/charges'),
                  _NavItem(icon: Icons.campaign_rounded, label: l10n.menuAnnouncements, route: '/announcements', isActive: location == '/announcements'), // NOVO
                ],
              ),
            ),
          ),
          _NavItem(icon: Icons.settings_rounded, label: l10n.menuSettings, route: '/settings', isActive: location == '/settings'),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Aulynza v0.1.0',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 11),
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

  const _NavItem({required this.icon, required this.label, required this.route, required this.isActive});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: isActive ? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white.withValues(alpha: 0.15)) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => context.go(route),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icon, color: isActive ? (isDark ? AppColors.accent : Colors.white) : (isDark ? Colors.white60 : Colors.white70), size: 22),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    color: isActive ? Colors.white : (isDark ? Colors.white60 : Colors.white70),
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