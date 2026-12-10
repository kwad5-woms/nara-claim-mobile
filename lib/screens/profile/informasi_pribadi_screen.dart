import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/account.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'vehicle_detail_screen.dart';
import 'vehicle_form_screen.dart';

/// "Informasi Pribadi": the customer's personal data plus registered vehicles.
class InformasiPribadiScreen extends ConsumerStatefulWidget {
  const InformasiPribadiScreen({super.key});

  @override
  ConsumerState<InformasiPribadiScreen> createState() =>
      _InformasiPribadiScreenState();
}

class _InformasiPribadiScreenState
    extends ConsumerState<InformasiPribadiScreen> {
  final _formKey = GlobalKey<FormState>();
  late final UserProfile _initial = ref.read(profileProvider);
  late final _name = TextEditingController(text: _initial.name);
  late final _phone = TextEditingController(text: _initial.phone);
  late final _email = TextEditingController(text: _initial.email);
  late final _nik = TextEditingController(text: _initial.nik);
  late final _address = TextEditingController(text: _initial.address);
  late final _province = TextEditingController(text: _initial.province);
  late final _city = TextEditingController(text: _initial.city);
  late final _district = TextEditingController(text: _initial.district);
  late final _postalCode = TextEditingController(text: _initial.postalCode);

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _email,
      _nik,
      _address,
      _province,
      _city,
      _district,
      _postalCode,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(profileProvider.notifier)
        .save(
          UserProfile(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
            nik: _nik.text.trim(),
            address: _address.text.trim(),
            province: _province.text.trim(),
            city: _city.text.trim(),
            district: _district.text.trim(),
            postalCode: _postalCode.text.trim(),
          ),
        );
    FocusScope.of(context).unfocus();
    showSnack(context, 'Informasi pribadi berhasil disimpan.');
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehiclesProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleBar(title: 'Informasi Pribadi'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _CardTitle(
                            'Informasi Pribadi',
                            subtitle: 'Lengkapi informasi diri untuk memudahkan proses pengajuan klaim.',
                          ),
                          const SizedBox(height: 14),
                          LabeledTextField(
                            label: 'Nama Lengkap',
                            controller: _name,
                            required: true,
                            textCapitalization: TextCapitalization.words,
                          ),
                          LabeledTextField(
                            label: 'Nomor Telepon',
                            controller: _phone,
                            required: true,
                            keyboardType: TextInputType.phone,
                            validator: (v) =>
                                RegExp(
                                  r'^(\+62|0)8\d{7,12}$',
                                ).hasMatch(v.replaceAll(RegExp(r'[\s-]'), ''))
                                ? null
                                : 'Nomor telepon tidak valid.',
                          ),
                          LabeledTextField(
                            label: 'Email',
                            controller: _email,
                            required: true,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) =>
                                RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                    .hasMatch(v)
                                ? null
                                : 'Email tidak valid.',
                          ),
                          LabeledTextField(
                            label: 'NIK',
                            controller: _nik,
                            required: true,
                            keyboardType: TextInputType.number,
                            maxLength: 16,
                            validator: (v) => RegExp(r'^\d{16}$').hasMatch(v)
                                ? null
                                : 'NIK harus 16 digit angka.',
                          ),
                          LabeledTextField(
                            label: 'Alamat Lengkap',
                            controller: _address,
                            required: true,
                            maxLines: 2,
                          ),
                          _Pair(
                            LabeledTextField(
                              label: 'Provinsi',
                              controller: _province,
                              required: true,
                              textCapitalization: TextCapitalization.words,
                            ),
                            LabeledTextField(
                              label: 'Kota/Kabupaten',
                              controller: _city,
                              required: true,
                              textCapitalization: TextCapitalization.words,
                            ),
                          ),
                          _Pair(
                            LabeledTextField(
                              label: 'Kecamatan',
                              controller: _district,
                              required: true,
                              textCapitalization: TextCapitalization.words,
                            ),
                            LabeledTextField(
                              label: 'Kode Pos',
                              controller: _postalCode,
                              required: true,
                              keyboardType: TextInputType.number,
                              maxLength: 5,
                              validator: (v) => RegExp(r'^\d{5}$').hasMatch(v)
                                  ? null
                                  : 'Kode pos 5 digit.',
                            ),
                          ),
                          const SizedBox(height: 4),
                          PrimaryButton(
                            label: 'Simpan Perubahan',
                            onPressed: _save,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _CardTitle('Kendaraan Terdaftar'),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${vehicles.length} kendaraan terdaftar',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                            const Pill(
                              text: 'Aktif',
                              bg: AppColors.successSoft,
                              fg: AppColors.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final v in vehicles) ...[
                          VehicleCard(vehicle: v),
                          const SizedBox(height: 10),
                        ],
                        SecondaryButton(
                          label: 'Tambah Kendaraan',
                          icon: Icons.add_circle_outline,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const VehicleFormScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Registered-vehicle card: tap opens the detail, "Edit" opens the form.
class VehicleCard extends StatelessWidget {
  const VehicleCard({super.key, required this.vehicle});
  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => nav.push(
          MaterialPageRoute(
            builder: (_) => VehicleDetailScreen(id: vehicle.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      vehicle.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppColors.textMuted),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                '${vehicle.plate}  ·  ${vehicle.year}  ·  ${vehicle.color}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => nav.push(
                    MaterialPageRoute(
                      builder: (_) => VehicleFormScreen(vehicle: vehicle),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    visualDensity: VisualDensity.compact,
                  ),
                  child: const Text(
                    'Edit',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.title, {this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 3),
        Text(
          subtitle!,
          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    ],
  );
}

/// Two fields side by side.
class _Pair extends StatelessWidget {
  const _Pair(this.left, this.right);
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: left),
      const SizedBox(width: 10),
      Expanded(child: right),
    ],
  );
}
