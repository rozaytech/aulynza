import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aulynza_ui/aulynza_ui.dart';

void main() {
  runApp(const ProviderScope(child: AulynzaPortalApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const PortalHomePage(),
    ),
  ],
);

class AulynzaPortalApp extends StatelessWidget {
  const AulynzaPortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Aulynza Portal',
      theme: AppTheme.light,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

class PortalHomePage extends StatelessWidget {
  const PortalHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aulynza Portal'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person_outline, size: 72, color: AppColors.accent),
            const SizedBox(height: 24),
            Text(
              'Portal do Encarregado',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Fundação do Módulo Web Inicializada'),
          ],
        ),
      ),
    );
  }
}