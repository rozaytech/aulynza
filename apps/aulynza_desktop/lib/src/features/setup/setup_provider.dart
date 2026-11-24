import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/database_provider.dart';
import 'data/school_repository.dart';

final hasSchoolProvider = FutureProvider<bool>((ref) async {
  final db = ref.watch(databaseProvider);
  final repo = SchoolRepository(db);
  return repo.hasSchool();
});