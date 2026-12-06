import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:aulynza_local_db/aulynza_local_db.dart';
import 'package:aulynza_desktop/l10n/app_localizations.dart';
import '../../../providers/database_provider.dart';
import '../data/announcement_repository.dart';

class AddAnnouncementDialog extends ConsumerStatefulWidget {
  final Announcement? announcementToEdit;

  const AddAnnouncementDialog({super.key, this.announcementToEdit});

  @override
  ConsumerState<AddAnnouncementDialog> createState() => _AddAnnouncementDialogState();
}

class _AddAnnouncementDialogState extends ConsumerState<AddAnnouncementDialog> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _authorController = TextEditingController();
  String? _filePath;
  String? _fileType;
  bool _isLoading = false;

  bool get isEditing => widget.announcementToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final a = widget.announcementToEdit!;
      _titleController.text = a.title;
      _contentController.text = a.content;
      _authorController.text = a.authorName;
      _filePath = a.filePath;
      _fileType = a.fileType;
    }
  }

  Future<void> _pickFile() async {
    const typeGroup = XTypeGroup(label: 'Ficheiros', extensions: ['jpg', 'jpeg', 'png', 'pdf']);
    final XFile? file = await openFile(acceptedTypeGroups: [typeGroup]);

    if (file != null && file.path.isNotEmpty) {
      final sourceFile = File(file.path);
      final ext = p.extension(sourceFile.path).toLowerCase();
      
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = 'news_${DateTime.now().millisecondsSinceEpoch}$ext';
      final destFile = File(p.join(appDir.path, fileName));
      
      await sourceFile.copy(destFile.path);
      setState(() {
        _filePath = destFile.path;
        _fileType = (ext == '.pdf') ? 'pdf' : 'image';
      });
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    final author = _authorController.text.trim();

    if (title.isEmpty || content.isEmpty || author.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha todos os campos obrigatórios.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final db = ref.read(databaseProvider);
      final repo = AnnouncementRepository(db);
      
      if (isEditing) {
        await repo.updateAnnouncement(
          id: widget.announcementToEdit!.id,
          title: title,
          content: content,
          authorName: author,
          filePath: _filePath,
          fileType: _fileType,
        );
      } else {
        await repo.addAnnouncement(
          title: title,
          content: content,
          authorName: author,
          filePath: _filePath,
          fileType: _fileType,
        );
      }
      
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      title: Text(isEditing ? 'Editar Comunicado' : 'Novo Comunicado', style: const TextStyle(fontWeight: FontWeight.bold)),
      content: SizedBox(
        width: 700,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Título do Comunicado', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _authorController,
                decoration: const InputDecoration(labelText: 'Assinatura (Ex: Direcção, Prof. João)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contentController,
                maxLines: 6,
                decoration: const InputDecoration(labelText: 'Corpo do Comunicado', border: OutlineInputBorder(), alignLabelWithHint: true),
              ),
              const SizedBox(height: 24),
              
              InkWell(
                onTap: _pickFile,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? Colors.white12 : Colors.black12, style: BorderStyle.solid),
                  ),
                  child: _filePath != null
                      ? (_fileType == 'image'
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(File(_filePath!), fit: BoxFit.contain),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.picture_as_pdf, size: 48, color: AppColors.error),
                                const SizedBox(height: 8),
                                Text('Ficheiro PDF Anexado', style: TextStyle(color: isDark ? Colors.white54 : AppColors.secondary)),
                              ],
                            ))
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.attach_file, size: 48, color: isDark ? Colors.white54 : AppColors.secondary),
                            const SizedBox(height: 8),
                            Text('Anexar Imagem ou PDF (Opcional)', style: TextStyle(color: isDark ? Colors.white54 : AppColors.secondary)),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        ElevatedButton.icon(
          onPressed: _isLoading ? null : _save,
          icon: _isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
          label: Text(isEditing ? 'Guardar Alterações' : 'Publicar Comunicado'),
          style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
        ),
      ],
    );
  }
}