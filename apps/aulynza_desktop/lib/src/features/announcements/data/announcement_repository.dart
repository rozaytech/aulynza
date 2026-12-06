import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

class AnnouncementRepository {
  final LocalDatabase db;
  final _uuid = const Uuid();

  AnnouncementRepository(this.db);

  Stream<List<Announcement>> watchAllAnnouncements() {
    return (db.select(db.announcements)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.publishedAt)]))
      .watch();
  }

  Future<void> addAnnouncement({
    required String title,
    required String content,
    required String authorName,
    String? filePath,
    String? fileType,
  }) async {
    final now = DateTime.now();
    await db.into(db.announcements).insert(
          AnnouncementsCompanion.insert(
            id: _uuid.v4(),
            title: title,
            content: content,
            authorName: authorName,
            filePath: Value(filePath),
            fileType: Value(fileType),
            publishedAt: now,
            createdAt: now,
          ),
        );
  }

  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String content,
    required String authorName,
    String? filePath,
    String? fileType,
  }) async {
    await (db.update(db.announcements)..where((t) => t.id.equals(id))).write(
      AnnouncementsCompanion(
        title: Value(title),
        content: Value(content),
        authorName: Value(authorName),
        filePath: Value(filePath),
        fileType: Value(fileType),
        syncedAt: const Value(null), // Força a re-sincronização
      ),
    );
  }

  Future<void> markAsSynced(String id) async {
    await (db.update(db.announcements)..where((t) => t.id.equals(id))).write(
      AnnouncementsCompanion(syncedAt: Value(DateTime.now())),
    );
  }

  Future<void> deleteAnnouncement(String id) async {
    await (db.update(db.announcements)..where((t) => t.id.equals(id))).write(
      AnnouncementsCompanion(deletedAt: Value(DateTime.now())),
    );
  }
}