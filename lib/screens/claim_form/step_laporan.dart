import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../state/account.dart';
import '../../state/claims.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'location_picker_screen.dart';

/// Field → error message for step 1. Empty map means valid.
Map<String, String> laporanErrors(ClaimDraft d) => {
  if (d.incidentAt.isAfter(DateTime.now()))
    'when': 'Waktu kejadian tidak boleh di masa depan.',
  if (d.address.trim().isEmpty) 'address': 'Lokasi kejadian wajib diisi.',
  if (d.chronology.trim().isEmpty)
    'chronology': 'Kronologi kejadian wajib diisi.',
};

class StepLaporan extends ConsumerStatefulWidget {
  const StepLaporan({
    super.key,
    required this.draft,
    required this.showErrors,
    required this.onChanged,
  });
  final ClaimDraft draft;
  final bool showErrors;
  final VoidCallback onChanged;

  @override
  ConsumerState<StepLaporan> createState() => _StepLaporanState();
}

class _StepLaporanState extends ConsumerState<StepLaporan> {
  late final _address = TextEditingController(text: widget.draft.address);
  late final _chronology = TextEditingController(text: widget.draft.chronology);

  ClaimDraft get d => widget.draft;

  @override
  void dispose() {
    _address.dispose();
    _chronology.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: d.incidentAt.isAfter(now) ? now : d.incidentAt,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
    );
    if (picked == null) return;
    d.incidentAt = DateTime(
      picked.year,
      picked.month,
      picked.day,
      d.incidentAt.hour,
      d.incidentAt.minute,
    );
    widget.onChanged();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(d.incidentAt),
    );
    if (picked == null) return;
    final t = d.incidentAt;
    d.incidentAt = DateTime(t.year, t.month, t.day, picked.hour, picked.minute);
    widget.onChanged();
  }

  Future<void> _pickLocation() async {
    final result = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(
          initialLat: d.latitude,
          initialLng: d.longitude,
        ),
      ),
    );
    if (result == null) return;
    d
      ..latitude = result.latitude
      ..longitude = result.longitude;
    if (result.address != null) {
      d.address = result.address!;
      _address.text = result.address!;
    }
    widget.onChanged();
  }

  Future<void> _pickVehicle() async {
    final picked = await showModalBottomSheet<Vehicle>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Pilih kendaraan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
            for (final v in ref.read(vehiclesProvider))
              ListTile(
                leading: const Icon(
                  Icons.directions_car_outlined,
                  color: AppColors.accent,
                ),
                title: Text(
                  v.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('${v.plate}  ·  Polis ${v.policyLabel}'),
                trailing: v.id == d.vehicle.id
                    ? const Icon(Icons.check, color: AppColors.accent)
                    : null,
                onTap: () => Navigator.of(context).pop(v),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    d.vehicle = picked;
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.showErrors
        ? laporanErrors(d)
        : const <String, String>{};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.all(10),
          radius: 13,
          child: InkWell(
            onTap: _pickVehicle,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.directions_car_outlined,
                    size: 20,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Overline('Kendaraan terdaftar'),
                      const SizedBox(height: 2),
                      Text(
                        d.vehicle.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${d.vehicle.plate}  ·  Polis ${d.vehicle.policyLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Text(
                  'Ubah',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 16,
                  color: AppColors.accent,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 11),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Tanggal kejadian', required: true),
                  PickerField(
                    text: dateFmt.format(d.incidentAt),
                    icon: Icons.calendar_today_outlined,
                    onTap: _pickDate,
                    hasError: errors.containsKey('when'),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FieldLabel('Waktu kejadian', required: true),
                  PickerField(
                    text: TimeOfDay.fromDateTime(d.incidentAt).format(context),
                    icon: Icons.schedule,
                    onTap: _pickTime,
                    hasError: errors.containsKey('when'),
                  ),
                ],
              ),
            ),
          ],
        ),
        ErrorText(errors['when']),
        const SizedBox(height: 9),
        Row(
          children: [
            const Expanded(
              child: FieldLabel('Lokasi kejadian', required: true),
            ),
            InkWell(
              onTap: _pickLocation,
              child: const Padding(
                padding: EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(Icons.my_location, size: 14, color: AppColors.accent),
                    SizedBox(width: 4),
                    Text(
                      'Gunakan Lokasi Kejadian',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        TextField(
          controller: _address,
          onChanged: (v) {
            d.address = v;
            widget.onChanged();
          },
          maxLines: null,
          decoration: InputDecoration(
            hintText: 'Tulis alamat atau pilih titik di peta',
            prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
            errorText: errors['address'],
          ),
        ),
        if (d.latitude != null)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              'Titik peta: ${d.latitude!.toStringAsFixed(6)}, ${d.longitude!.toStringAsFixed(6)}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ),
        const SizedBox(height: 9),
        const FieldLabel('Jenis kejadian', required: true),
        SelectField<String>(
          value: d.incidentType,
          items: incidentTypes,
          onChanged: (v) {
            d.incidentType = v;
            widget.onChanged();
          },
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: () {
            d.thirdParty = !d.thirdParty;
            widget.onChanged();
          },
          child: Row(
            children: [
              SizedBox(
                width: 24,
                height: 32,
                child: Checkbox(
                  value: d.thirdParty,
                  onChanged: (v) {
                    d.thirdParty = v ?? false;
                    widget.onChanged();
                  },
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Pihak Ketiga',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const FieldLabel('Kronologi kejadian', required: true),
        TextField(
          controller: _chronology,
          onChanged: (v) {
            d.chronology = v;
            widget.onChanged();
          },
          minLines: 3,
          maxLines: 6,
          maxLength: 5000,
          decoration: InputDecoration(
            hintText: 'Tulis bagaimana kejadian berlangsung.',
            errorText: errors['chronology'],
          ),
        ),
      ],
    );
  }
}
