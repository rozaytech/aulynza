import 'package:flutter/material.dart';
import 'package:aulynza_ui/aulynza_ui.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

class PortalAnnouncementDetailPage extends StatelessWidget {
  const PortalAnnouncementDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final announcement = GoRouterState.of(context).extra as Map<String, dynamic>?;

    if (announcement == null) {
      return const Scaffold(body: Center(child: Text('Comunicado Não Encontrado.')));
    }

    final date = DateTime.parse(announcement['date']);
    final filePath = announcement['file_path'] as String?;
    final fileType = announcement['file_type'] as String?;
    final fileUrl = (filePath != null && filePath.isNotEmpty) ? 'http://localhost:3333$filePath' : null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Detalhes do Comunicado', style: TextStyle(color: AppColors.text, fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        iconTheme: const IconThemeData(color: AppColors.text),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(40.0),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  announcement['title'],
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.text),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 16, color: AppColors.secondary),
                    const SizedBox(width: 8),
                    Text(DateFormat('dd/MM/yyyy HH:mm').format(date), style: const TextStyle(color: AppColors.secondary, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 32),
                
                if (fileUrl != null) ...[
                  if (fileType == 'image')
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        fileUrl,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Container(
                          height: 200,
                          color: Colors.grey.shade200,
                          child: const Center(child: Text('Imagem Não Disponível')),
                        ),
                      ),
                    )
                  else if (fileType == 'pdf')
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf, size: 48, color: AppColors.error),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Text('Documento PDF Anexado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                          TextButton(onPressed: () {}, child: const Text('Abrir')),
                        ],
                      ),
                    ),
                  const SizedBox(height: 32),
                ],

                Text(
                  announcement['content'],
                  style: const TextStyle(fontSize: 16, height: 1.8, color: AppColors.text),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}