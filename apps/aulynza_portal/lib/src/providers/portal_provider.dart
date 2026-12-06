import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';

final dashboardDataProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getDashboardData();
});

final gradesProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getGrades();
});

final attendanceProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getAttendance();
});

final financeProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getFinance();
});

final announcementsProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final apiClient = ref.watch(apiClientProvider);
  return apiClient.getAnnouncements();
});