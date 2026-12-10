import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

void openAttachment(BuildContext context, String title, Attachment file) =>
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => AttachmentPreviewScreen(title: title, file: file),
      ),
    );

/// "Pratinjau Dokumen" — full-screen preview of a photo or document.
class AttachmentPreviewScreen extends StatelessWidget {
  const AttachmentPreviewScreen({
    super.key,
    required this.title,
    required this.file,
  });
  final String title;
  final Attachment file;

  @override
  Widget build(BuildContext context) {
    final ext = file.name.split('.').last.toUpperCase();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TitleBar(title: title),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Periksa nama berkas dan keterbacaan dokumen.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    AppCard(
                      child: Row(
                        children: [
                          Icon(
                            file.isPdf
                                ? Icons.picture_as_pdf_outlined
                                : Icons.image_outlined,
                            color: AppColors.accent,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              file.name,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Pill(
                            text: ext,
                            bg: AppColors.soft,
                            fg: AppColors.accent,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            file.sizeLabel,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Pill(
                            text: 'Berhasil',
                            bg: AppColors.successSoft,
                            fg: AppColors.success,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          color: AppColors.text,
                          child: file.isPdf
                              ? const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.picture_as_pdf_outlined,
                                        size: 64,
                                        color: Colors.white,
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Dokumen PDF siap dikirim',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                )
                              : InteractiveViewer(
                                  child: Image.file(
                                    File(file.path),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: SecondaryButton(
                label: 'Tutup Pratinjau',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
