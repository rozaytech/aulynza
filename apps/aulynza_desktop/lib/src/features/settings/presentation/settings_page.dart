import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go('/dashboard'),
              ),
              const SizedBox(width: 8),
              Text(l10n.settingsTitle, style: Theme.of(context).textTheme.headlineMedium),
            ],
          ),
          const SizedBox(height: 32),
          Text(l10n.appearanceSection, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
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
                onChanged: (val) {
                  if (val != null) ref.read(themeModeProvider.notifier).state = val;
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(l10n.regionLangSection, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(l10n.languageLabel),
              trailing: DropdownButton<Locale>(
                value: locale,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: Locale('pt', 'MZ'), child: Text('Português (MZ)')),
                  DropdownMenuItem(value: Locale('en', 'US'), child: Text('English (US)')),
                ],
                onChanged: (val) {
                  if (val != null) ref.read(localeProvider.notifier).state = val;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}