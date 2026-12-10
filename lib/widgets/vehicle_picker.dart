import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// "Kendaraan terdaftar" card with an "Ubah" action that opens
/// [showVehiclePicker]. Used on Profil and in the claim form.
class VehicleSelectCard extends StatelessWidget {
  const VehicleSelectCard({
    super.key,
    required this.vehicle,
    required this.onTap,
  });
  final Vehicle vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(10),
    radius: 13,
    child: InkWell(
      onTap: onTap,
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
                  vehicle.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${vehicle.plate}  ·  Polis ${vehicle.policyLabel}',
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
  );
}

/// Bottom sheet "Pilih kendaraan"; returns the tapped vehicle, or null.
Future<Vehicle?> showVehiclePicker(
  BuildContext context, {
  required List<Vehicle> vehicles,
  required String selectedId,
}) => showModalBottomSheet<Vehicle>(
  context: context,
  backgroundColor: AppColors.surface,
  isScrollControlled: true,
  builder: (context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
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
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final v in vehicles)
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
                    trailing: v.id == selectedId
                        ? const Icon(Icons.check, color: AppColors.accent)
                        : null,
                    onTap: () => Navigator.of(context).pop(v),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  ),
);
