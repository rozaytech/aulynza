import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.light;
});

final localeProvider = StateProvider<Locale>((ref) {
  return const Locale('pt', 'MZ');
});