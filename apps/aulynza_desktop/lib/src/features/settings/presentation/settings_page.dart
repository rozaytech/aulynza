import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurações'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text('Aparência', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.color_lens),
              title: const Text('Tema da Aplicação'),
              trailing: DropdownButton<ThemeMode>(
                value: themeMode,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: ThemeMode.light, child: Text('Claro')),
                  DropdownMenuItem(value: ThemeMode.dark, child: Text('Escuro')),
                  DropdownMenuItem(value: ThemeMode.system, child: Text('Sistema')),
                ],
                onChanged: (val) {
                  if (val != null) ref.read(themeModeProvider.notifier).state = val;
                },
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Região e Idioma', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Idioma'),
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