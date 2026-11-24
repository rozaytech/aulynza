import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'database_provider.dart';
import '../features/setup/data/school_repository.dart';

final schoolProvider = FutureProvider<School?>((ref) async {
  final db = ref.watch(databaseProvider);
  final repo = SchoolRepository(db);
  return repo.getSchool();
});