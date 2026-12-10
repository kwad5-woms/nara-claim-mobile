import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/claims.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../attachment_preview_screen.dart';

const _maxBytes = 5 * 1024 * 1024;

String? dokumenError(ClaimDraft d) {
  final missing = DocumentType.values.where(
    (t) => t.required && !d.documents.containsKey(t),
  );
  return missing.isEmpty
      ? null
      : '${missing.map((t) => t.label).join(' dan ')} wajib diunggah.';
}

/// Step 3. Meeting revision: no "jenis dokumen" dropdown up front — the user
/// taps "Tambah Dokumen", picks a type, then uploads. Uploaded types disappear
/// from the choice list.
class StepDokumen extends StatelessWidget {
  const StepDokumen({
    super.key,
    required this.draft,
    required this.showErrors,
    required this.onChanged,
  });
  final ClaimDraft draft;
  final bool showErrors;
  final VoidCallback onChanged;

  List<DocumentType> get _remaining => DocumentType.values
      .where((t) => !draft.documents.containsKey(t))
      .toList();

  Future<void> _add(BuildContext context) async {
    final type = await showModalBottomSheet<DocumentType>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Jenis Dokumen',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            for (final t in _remaining)
              ListTile(
                leading: const Icon(
                  Icons.description_outlined,
                  color: AppColors.accent,
                ),
                title: Text(
                  t.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  t.required ? 'Wajib' : 'Opsional',
                  style: TextStyle(
                    fontSize: 12,
                    color: t.required ? AppColors.error : AppColors.textMuted,
                  ),
                ),
                onTap: () => Navigator.of(context).pop(t),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (type == null) return;
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (files.isEmpty) return;
    final file = files.first;
    final size = await file.length() ?? 0;
    if (!context.mounted) return;
    final ext = file.extension?.toLowerCase();
    if (!['jpg', 'jpeg', 'png', 'pdf'].contains(ext) ||
        size > _maxBytes ||
        file.path == null) {
      showSnack(
        context,
        'Dokumen harus berformat JPG, PNG, atau PDF dan maksimal 5 MB.',
      );
      return;
    }
    draft.documents[type] = Attachment(
      name: file.name,
      path: file.path!,
      sizeBytes: size,
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final error = dokumenError(draft);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          icon: Icons.description_outlined,
          title: 'Unggah Dokumen',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_remaining.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _add(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Tambah Dokumen'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.text,
                    minimumSize: const Size.fromHeight(46),
                    side: const BorderSide(color: AppColors.checkboxBorder),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              const Text(
                'JPG, PNG, atau PDF · Maksimal 5 MB per file.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              for (final type in DocumentType.values) ...[
                const Divider(height: 24, color: AppColors.border),
                if (draft.documents[type] case final file?)
                  _DocumentRow(
                    type: type,
                    file: file,
                    onView: () => openAttachment(
                      context,
                      'Pratinjau ${type.label}',
                      file,
                    ),
                    onDelete: () {
                      draft.documents.remove(type);
                      onChanged();
                    },
                  )
                else ...[
                  Text(
                    _typeTitle(type),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Belum diunggah',
                    style: TextStyle(
                      fontSize: 12,
                      color: showErrors && type.required
                          ? AppColors.error
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: error == null ? AppColors.successSoft : AppColors.soft,
            borderRadius: BorderRadius.circular(12),
            border: showErrors && error != null
                ? Border.all(color: AppColors.errorBorder)
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                error == null ? Icons.check_circle_outline : Icons.info_outline,
                size: 18,
                color: error == null ? AppColors.success : AppColors.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error == null
                          ? 'Dokumen wajib sudah lengkap'
                          : 'Tips Upload Dokumen',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      error == null
                          ? 'Periksa kembali foto dan dokumen sebelum mengirim.'
                          : 'SIM dan STNK wajib diunggah. Surat Keterangan Kepolisian opsional. '
                                'Pastikan semua informasi terbaca.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showErrors) ErrorText(error),
      ],
    );
  }
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({
    required this.type,
    required this.file,
    required this.onView,
    required this.onDelete,
  });
  final DocumentType type;
  final Attachment file;
  final VoidCallback onView;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _typeTitle(type),
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 40,
              height: 40,
              color: AppColors.soft,
              child: file.isPdf
                  ? const Icon(
                      Icons.picture_as_pdf_outlined,
                      color: AppColors.accent,
                    )
                  : Image.file(
                      File(file.path),
                      fit: BoxFit.cover,
                      cacheWidth: 120,
                    ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '✓ Berhasil · ${file.sizeLabel}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.success,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: onView,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.text,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
            child: const Text('Lihat'),
          ),
          IconButton(
            tooltip: 'Hapus dokumen',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
          ),
        ],
      ),
    ],
  );
}

String _typeTitle(DocumentType t) =>
    t.required ? '${t.label} *' : '${t.label} (opsional)';
