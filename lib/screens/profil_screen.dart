import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../state/session.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'auth/login_screen.dart';

class ProfilScreen extends ConsumerWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loginId = ref.watch(loginIdProvider);
    final vehicle = vehicles.first;
    void comingSoon() =>
        showSnack(context, 'Fitur ini belum tersedia di prototype.');

    Widget tile(IconData icon, String label) => InkWell(
      onTap: comingSoon,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            _IconBox(icon),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );

    return Column(
      children: [
        const TitleBar(title: 'Profil', showBack: false),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: AppColors.dark,
                  borderRadius: BorderRadius.circular(21),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.person_outline, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Overline(
                            'Akun E-Claim',
                            color: AppColors.darkAccent,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            currentUser.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            loginId,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.darkText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Overline('Kendaraan terdaftar'),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: comingSoon,
                      child: Row(
                        children: [
                          const _IconBox(
                            Icons.directions_car_outlined,
                            filled: true,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle.name,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${vehicle.plate}  ·  Polis ${vehicle.policyNumber}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right,
                            color: AppColors.textMuted,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Overline('Pengaturan'),
                    const SizedBox(height: 4),
                    tile(Icons.person_outline, 'Informasi pribadi'),
                    const Divider(height: 1, color: AppColors.border),
                    tile(Icons.verified_user_outlined, 'Keamanan akun'),
                    const Divider(height: 1, color: AppColors.border),
                    tile(Icons.headset_mic_outlined, 'Pusat bantuan'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SecondaryButton(
                label: 'Keluar',
                icon: Icons.logout,
                foreground: AppColors.error,
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox(this.icon, {this.filled = false});
  final IconData icon;
  final bool filled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: filled ? AppColors.soft : AppColors.background,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(icon, size: 20, color: AppColors.accent),
  );
}
