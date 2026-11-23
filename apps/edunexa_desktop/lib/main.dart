import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:edunexa_ui/edunexa_ui.dart';

void main() {
  runApp(const ProviderScope(child: EduNexaDesktopApp()));
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DesktopHomePage(),
    ),
  ],
);

class EduNexaDesktopApp extends StatelessWidget {
  const EduNexaDesktopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'EduNexa Desk',
      theme: AppTheme.light,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

class DesktopHomePage extends StatelessWidget {
  const DesktopHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EduNexa Desk'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.school_outlined, size: 72, color: AppColors.primary),
            const SizedBox(height: 24),
            Text(
              'Bem-vindo ao EduNexa',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Fundação do Módulo Desktop Inicializada'),
          ],
        ),
      ),
    );
  }
}