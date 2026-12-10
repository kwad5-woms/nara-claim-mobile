import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/account.dart';
import '../../widgets/common.dart';

/// Add a vehicle, or edit [vehicle] when given.
class VehicleFormScreen extends ConsumerStatefulWidget {
  const VehicleFormScreen({super.key, this.vehicle});
  final Vehicle? vehicle;

  @override
  ConsumerState<VehicleFormScreen> createState() => _VehicleFormScreenState();
}

class _VehicleFormScreenState extends ConsumerState<VehicleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _v = widget.vehicle;
  late final _name = TextEditingController(text: _v?.name);
  late final _plate = TextEditingController(text: _v?.plate);
  late final _year = TextEditingController(text: _v?.year.toString());
  late final _color = TextEditingController(text: _v?.color);
  late final _chassis = TextEditingController(text: _v?.chassisNumber);
  late final _engine = TextEditingController(text: _v?.engineNumber);
  late Ownership? _ownership = _v?.ownership;
  bool _showErrors = false;

  @override
  void dispose() {
    for (final c in [_name, _plate, _year, _color, _chassis, _engine]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    setState(() => _showErrors = true);
    final valid = _formKey.currentState!.validate();
    if (!valid || _ownership == null) return;
    String? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim().toUpperCase();
    ref
        .read(vehiclesProvider.notifier)
        .save(
          Vehicle(
            id: _v?.id ?? 'v${DateTime.now().microsecondsSinceEpoch}',
            name: _name.text.trim(),
            plate: _plate.text.trim().toUpperCase(),
            year: int.parse(_year.text.trim()),
            color: _color.text.trim(),
            ownership: _ownership!,
            policyNumber: _v?.policyNumber,
            chassisNumber: optional(_chassis),
            engineNumber: optional(_engine),
          ),
        );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _v == null
                ? 'Kendaraan berhasil ditambahkan.'
                : 'Data kendaraan berhasil disimpan.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final maxYear = DateTime.now().year + 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TitleBar(title: _v == null ? 'Tambah Kendaraan' : 'Edit Kendaraan'),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    SectionCard(
                      icon: Icons.directions_car_outlined,
                      title: 'Data Kendaraan',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabeledTextField(
                            label: 'Merek dan Model',
                            controller: _name,
                            hint: 'Contoh: Honda CR-V Turbo',
                            required: true,
                            textCapitalization: TextCapitalization.words,
                          ),
                          LabeledTextField(
                            label: 'Nomor Polisi',
                            controller: _plate,
                            hint: 'Contoh: B 1829 BGM',
                            required: true,
                            textCapitalization: TextCapitalization.characters,
                            validator: (v) =>
                                RegExp(
                                  r'^[A-Za-z]{1,2}\s?\d{1,4}\s?[A-Za-z]{0,3}$',
                                ).hasMatch(v)
                                ? null
                                : 'Format nomor polisi tidak valid.',
                          ),
                          LabeledTextField(
                            label: 'Tahun Kendaraan',
                            controller: _year,
                            hint: 'Contoh: 2023',
                            required: true,
                            keyboardType: TextInputType.number,
                            maxLength: 4,
                            validator: (v) {
                              final year = int.tryParse(v);
                              return year != null &&
                                      year >= 1980 &&
                                      year <= maxYear
                                  ? null
                                  : 'Tahun harus antara 1980 dan $maxYear.';
                            },
                          ),
                          LabeledTextField(
                            label: 'Warna',
                            controller: _color,
                            hint: 'Contoh: Hitam',
                            required: true,
                            textCapitalization: TextCapitalization.words,
                          ),
                          LabeledTextField(
                            label: 'Nomor Rangka (opsional)',
                            controller: _chassis,
                            hint: 'Lihat di STNK',
                            textCapitalization: TextCapitalization.characters,
                          ),
                          LabeledTextField(
                            label: 'Nomor Mesin (opsional)',
                            controller: _engine,
                            hint: 'Lihat di STNK',
                            textCapitalization: TextCapitalization.characters,
                          ),
                          const FieldLabel(
                            'Status Kepemilikan',
                            required: true,
                          ),
                          SelectField<Ownership>(
                            value: _ownership,
                            items: Ownership.values,
                            labelOf: (o) => o.label,
                            hint: 'Pilih status kepemilikan',
                            errorText: _showErrors && _ownership == null
                                ? 'Status kepemilikan wajib dipilih.'
                                : null,
                            onChanged: (o) => setState(() => _ownership = o),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(label: 'Simpan Kendaraan', onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}
