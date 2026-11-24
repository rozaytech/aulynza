import 'package:flutter_riverpod/flutter_riverpod.dart';

final searchStudentProvider = StateProvider<String>((ref) => '');
final filterYearProvider = StateProvider<String?>((ref) => null);
final filterClassProvider = StateProvider<String?>((ref) => null);