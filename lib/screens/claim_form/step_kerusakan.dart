import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../state/claims.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../attachment_preview_screen.dart';
import '../claim_detail_screen.dart' show PhotoThumb;

const _maxBytes = 5 * 1024 * 1024;

String? kerusakanError(ClaimDraft d) {
  if (d.areas.isEmpty) return 'Pilih minimal satu panel yang rusak.';
  if (d.damages.any((x) => x.photos.isEmpty)) {
    return 'Setiap bagian wajib memiliki foto kerusakan.';
  }
  if (d.region == null || d.workshop == null) {
    return 'Pilih wilayah dan bengkel tujuan.';
  }
  return null;
}

/// Step 2. Content follows the Figma Make "detail kerusakan" prototype
/// (area → bagian → kondisi → foto langsung), styled like the main design.
class StepKerusakan extends StatelessWidget {
  const StepKerusakan({
    super.key,
    required this.draft,
    required this.showErrors,
    required this.onChanged,
  });
  final ClaimDraft draft;
  final bool showErrors;
  final VoidCallback onChanged;

  ClaimDraft get d => draft;

  int _newId() => DateTime.now().microsecondsSinceEpoch;

  void _toggleArea(String area) {
    if (d.areas.contains(area)) {
      d.areas.remove(area);
      d.damages.removeWhere((x) => x.area == area);
    } else {
      d.areas.add(area);
      _addPart(area);
    }
    onChanged();
  }

  void _addPart(String area) {
    d.damages.add(
      DamageItem(
        id: _newId(),
        area: area,
        part: damageParts[area]!.first,
        condition: damageConditions.first,
      ),
    );
    onChanged();
  }

  void _update(DamageItem item, DamageItem updated) {
    final i = d.damages.indexWhere((x) => x.id == item.id);
    d.damages[i] = updated;
    onChanged();
  }

  /// Camera only — the meeting ruled out picking damage photos from the gallery.
  Future<void> _takePhoto(BuildContext context, DamageItem item) async {
    final shot = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 75,
      maxWidth: 1920,
    );
    if (shot == null) return;
    final size = await shot.length();
    if (!context.mounted) return;
    if (size > _maxBytes) {
      showSnack(context, 'Ukuran foto melebihi 5 MB. Silakan ambil ulang.');
      return;
    }
    final current = d.damages.firstWhere((x) => x.id == item.id);
    final photo = Attachment(
      name:
          'Foto ${(current.photos.length + 1).toString().padLeft(2, '0')} · ${current.part} ${current.area.toLowerCase()}.jpg',
      path: shot.path,
      sizeBytes: size,
    );
    _update(current, current.copyWith(photos: [...current.photos, photo]));
  }

  @override
  Widget build(BuildContext context) {
    final error = showErrors ? kerusakanError(d) : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          icon: Icons.directions_car_outlined,
          title: 'Panel yang Rusak *',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 4,
                children: [
                  for (final area in damageParts.keys)
                    _AreaChip(
                      label: area,
                      selected: d.areas.contains(area),
                      onTap: () => _toggleArea(area),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Anda dapat memilih lebih dari satu area.',
                style: TextStyle(fontSize: 11, color: AppColors.textMuted),
              ),
              if (showErrors && d.areas.isEmpty)
                const ErrorText('Pilih minimal satu panel yang rusak.'),
            ],
          ),
        ),
        for (final area in d.areas) ...[
          const SizedBox(height: 11),
          _AreaSection(
            area: area,
            items: d.damages.where((x) => x.area == area).toList(),
            showErrors: showErrors,
            onAddPart: () => _addPart(area),
            onRemove: (item) {
              d.damages.removeWhere((x) => x.id == item.id);
              onChanged();
            },
            onUpdate: _update,
            onTakePhoto: (item) => _takePhoto(context, item),
          ),
        ],
        const SizedBox(height: 11),
        SectionCard(
          icon: Icons.build_outlined,
          title: 'Bengkel Tujuan',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Wilayah/Daerah', required: true),
              SelectField<String>(
                value: d.region,
                hint: 'Pilih wilayah',
                items: workshopsByRegion.keys.toList(),
                errorText: showErrors && d.region == null
                    ? 'Wilayah wajib dipilih.'
                    : null,
                onChanged: (v) {
                  if (v != d.region) d.workshop = null;
                  d.region = v;
                  onChanged();
                },
              ),
              const SizedBox(height: 11),
              const FieldLabel('Bengkel Tujuan', required: true),
              SelectField<Workshop>(
                value: d.workshop,
                hint: d.region == null
                    ? 'Pilih wilayah terlebih dahulu'
                    : 'Pilih bengkel tujuan',
                items: d.region == null
                    ? const []
                    : workshopsByRegion[d.region]!,
                labelOf: (w) => w.name,
                errorText: showErrors && d.workshop == null
                    ? 'Bengkel wajib dipilih.'
                    : null,
                onChanged: (v) {
                  d.workshop = v;
                  onChanged();
                },
              ),
              if (d.region == null)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: Text(
                    'Pilih wilayah terlebih dahulu untuk melihat bengkel yang tersedia.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ),
              if (d.workshop case final w?) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        w.address,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        if (error != null) ErrorText(error),
      ],
    );
  }
}

class _AreaChip extends StatelessWidget {
  const _AreaChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.soft : AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? Icons.check : Icons.directions_car_outlined,
            size: 16,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

class _AreaSection extends StatelessWidget {
  const _AreaSection({
    required this.area,
    required this.items,
    required this.showErrors,
    required this.onAddPart,
    required this.onRemove,
    required this.onUpdate,
    required this.onTakePhoto,
  });
  final String area;
  final List<DamageItem> items;
  final bool showErrors;
  final VoidCallback onAddPart;
  final ValueChanged<DamageItem> onRemove;
  final void Function(DamageItem, DamageItem) onUpdate;
  final ValueChanged<DamageItem> onTakePhoto;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.car_crash_outlined,
              size: 18,
              color: AppColors.accent,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                area,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAddPart,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Tambah Komponen'),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.text,
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        for (final (i, item) in items.indexed) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8DF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.part} ${area.toLowerCase()}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Pill(text: area, bg: AppColors.soft, fg: AppColors.accent),
                    if (i > 0)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Hapus komponen',
                        icon: const Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: AppColors.error,
                        ),
                        onPressed: () => onRemove(item),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const FieldLabel('Komponen', required: true),
                SelectField<String>(
                  value: item.part,
                  items: damageParts[area]!,
                  onChanged: (v) => onUpdate(item, item.copyWith(part: v)),
                ),
                const SizedBox(height: 8),
                const FieldLabel('Kondisi', required: true),
                SelectField<String>(
                  value: item.condition,
                  items: damageConditions,
                  onChanged: (v) => onUpdate(item, item.copyWith(condition: v)),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final photo in item.photos)
                      PhotoThumb(
                        attachment: photo,
                        size: 80,
                        onTap: () => openAttachment(
                          context,
                          photo.name.replaceAll('.jpg', ''),
                          photo,
                        ),
                        onRemove: () => onUpdate(
                          item,
                          item.copyWith(
                            photos: [...item.photos]..remove(photo),
                          ),
                        ),
                      ),
                    _CameraTile(onTap: () => onTakePhoto(item)),
                  ],
                ),
                if (showErrors && item.photos.isEmpty)
                  const ErrorText('Ambil minimal 1 foto kerusakan.'),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _CameraTile extends StatelessWidget {
  const _CameraTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: AppColors.text, width: 1.2),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: const SizedBox(
        width: 80,
        height: 80,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_camera_outlined, size: 22),
            SizedBox(height: 4),
            Text(
              'Foto Langsung',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}
