import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../state/account.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import 'vehicle_form_screen.dart';

/// Read-only view of one registered vehicle.
class VehicleDetailScreen extends ConsumerWidget {
  const VehicleDetailScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(vehiclesProvider).firstWhere((v) => v.id == id);
    String orOptional(String? s) => (s ?? '').isEmpty ? '-' : s!;
    final rows = [
      ('Merek dan Model', v.name),
      ('Nomor Polisi', v.plate),
      ('Tahun Kendaraan', '${v.year}'),
      ('Warna', v.color),
      ('Nomor Rangka', orOptional(v.chassisNumber)),
      ('Nomor Mesin', orOptional(v.engineNumber)),
      ('Status Kepemilikan', v.ownership.label),
      ('Nomor Polis', v.policyLabel),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleBar(title: 'Detail Kendaraan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  SectionCard(
                    icon: Icons.directions_car_outlined,
                    title: v.name,
                    child: Column(
                      children: [
                        for (final (i, (label, value)) in rows.indexed) ...[
                          if (i > 0)
                            const Divider(height: 1, color: AppColors.border),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 130,
                                  child: Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    value,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            BottomActionBar(
              child: PrimaryButton(
                label: 'Edit Kendaraan',
                leadingIcon: Icons.edit_outlined,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => VehicleFormScreen(vehicle: v),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
