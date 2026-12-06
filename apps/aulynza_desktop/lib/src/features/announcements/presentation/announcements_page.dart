import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import '../../../providers/database_provider.dart';
import '../../../providers/api_provider.dart';
import '../data/announcement_repository.dart';
import 'add_announcement_dialog.dart';

class AnnouncementsPage extends ConsumerStatefulWidget {
  const AnnouncementsPage({super.key});

  @override
  ConsumerState<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends ConsumerState<AnnouncementsPage> {
  String? _syncingId;

  Future<void> _syncAnnouncement(Announcement a) async {
    setState(() => _syncingId = a.id);
    try {
      final apiClient = ref.read(desktopApiClientProvider);
      await apiClient.createAnnouncement(
        title: a.title,
        content: a.content,
        authorName: a.authorName,
        filePath: a.filePath,
        fileType: a.fileType,
      );
      
      final db = ref.read(databaseProvider);
      final repo = AnnouncementRepository(db);
      await repo.markAsSynced(a.id);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Comunicado Sincronizado com o Portal!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao sincronizar: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _syncingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final db = ref.watch(databaseProvider);
    final repo = AnnouncementRepository(db);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.menuAnnouncements, style: Theme.of(context).textTheme.headlineMedium),
              ElevatedButton.icon(
                onPressed: () => showDialog(context: context, builder: (_) => const AddAnnouncementDialog()),
                icon: const Icon(Icons.add),
                label: const Text('Novo Comunicado'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: StreamBuilder<List<Announcement>>(
              stream: repo.watchAllAnnouncements(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final announcements = snapshot.data ?? [];
                if (announcements.isEmpty) {
                  return Center(child: Text('Nenhum comunicado publicado.', style: const TextStyle(color: AppColors.secondary, fontSize: 16)));
                }

                return ListView.builder(
                  itemCount: announcements.length,
                  itemBuilder: (context, index) {
                    final a = announcements[index];
                    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(a.publishedAt);
                    final isSynced = a.syncedAt != null;
                    final isSyncing = _syncingId == a.id;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E293B) : AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (a.filePath != null && a.filePath!.isNotEmpty)
                            (a.fileType == 'image')
                              ? ClipRRect(
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                  child: Image.file(
                                    File(a.filePath!),
                                    height: 250,
                                    width: double.infinity,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const SizedBox(),
                                  ),
                                )
                              : Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.picture_as_pdf, color: AppColors.error, size: 32),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text('Documento PDF Anexado', style: TextStyle(color: isDark ? Colors.white : AppColors.text))),
                                    ],
                                  ),
                                ),
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(a.title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: isDark ? Colors.white : AppColors.text)),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                                          onPressed: () => showDialog(
                                            context: context, 
                                            builder: (_) => AddAnnouncementDialog(announcementToEdit: a),
                                          ),
                                        ),
                                        isSyncing
                                            ? const Padding(
                                                padding: EdgeInsets.all(12.0),
                                                child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)),
                                              )
                                            : IconButton(
                                                icon: Icon(
                                                  isSynced ? Icons.cloud_done : Icons.cloud_upload_outlined,
                                                  color: isSynced ? Colors.green : AppColors.secondary,
                                                ),
                                                tooltip: isSynced ? 'Sincronizado' : 'Sincronizar com o Portal',
                                                onPressed: isSynced ? null : () => _syncAnnouncement(a),
                                              ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                          onPressed: () {
                                            showDialog(
                                              context: context,
                                              builder: (ctx) => AlertDialog(
                                                title: const Text('Apagar Comunicado'),
                                                content: const Text('Tem a certeza que deseja apagar este comunicado?'),
                                                actions: [
                                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Não')),
                                                  ElevatedButton(
                                                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
                                                    onPressed: () async {
                                                      await repo.deleteAnnouncement(a.id);
                                                      if (ctx.mounted) Navigator.pop(ctx);
                                                    },
                                                    child: const Text('Sim'),
                                                  )
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.person, size: 16, color: AppColors.primary),
                                    const SizedBox(width: 4),
                                    Text(a.authorName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13)),
                                    const SizedBox(width: 16),
                                    const Icon(Icons.access_time, size: 16, color: AppColors.secondary),
                                    const SizedBox(width: 4),
                                    Text(dateStr, style: const TextStyle(color: AppColors.secondary, fontSize: 13)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(a.content, style: TextStyle(fontSize: 15, height: 1.5, color: isDark ? Colors.white70 : AppColors.text)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}