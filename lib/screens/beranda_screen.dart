import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../data/models.dart';
import '../state/claims.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'claim_detail_screen.dart';
import 'home_shell.dart';

class BerandaScreen extends ConsumerWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claims = ref.watch(claimsProvider);
    final shell = context.findAncestorStateOfType<HomeShellState>()!;
    int count(ClaimStatus s) => claims.where((c) => c.status == s).length;
    String two(int n) => n.toString().padLeft(2, '0');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.shield_outlined, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'E-Claim',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
              const Overline('Claimant', color: AppColors.accent),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            children: [
              _WelcomeCard(onCreate: shell.openClaimForm),
              const SizedBox(height: 15),
              const Overline('Ringkasan klaim'),
              const SizedBox(height: 8),
              // Meeting revision: 4 boxes — Total, Dalam Proses, Selesai, Revisi.
              Row(
                children: [
                  _SummaryTile(
                    icon: Icons.description_outlined,
                    value: two(claims.length),
                    label: 'Total Claim',
                  ),
                  const SizedBox(width: 8),
                  _SummaryTile(
                    icon: Icons.schedule,
                    value: two(count(ClaimStatus.inProgress)),
                    label: ClaimStatus.inProgress.label,
                    highlighted: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _SummaryTile(
                    icon: Icons.check_circle_outline,
                    value: two(count(ClaimStatus.close)),
                    label: ClaimStatus.close.label,
                  ),
                  const SizedBox(width: 8),
                  _SummaryTile(
                    icon: Icons.edit_note,
                    value: two(count(ClaimStatus.revise)),
                    label: ClaimStatus.revise.label,
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Klaim terbaru',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => shell.selectTab(1),
                    child: const Text(
                      'Lihat semua',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final claim in claims.take(3)) ...[
                ClaimCard(
                  claim: claim,
                  onTap: () => openClaimDetail(context, claim.number),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  const _WelcomeCard({required this.onCreate});
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(
      color: AppColors.dark,
      borderRadius: BorderRadius.circular(21),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Overline('Selamat datang', color: AppColors.darkAccent),
                  const SizedBox(height: 3),
                  Text(
                    'Halo, ${currentUser.firstName}!',
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.darkTile,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.directions_car_outlined,
                size: 33,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Text(
          'Laporkan kejadian dan pantau klaim kendaraan Anda di satu tempat.',
          style: TextStyle(fontSize: 13, color: AppColors.darkText),
        ),
        const SizedBox(height: 10),
        PrimaryButton(
          label: 'Buat Pengajuan Claim',
          leadingIcon: Icons.add,
          onPressed: onCreate,
        ),
      ],
    ),
  );
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.value,
    required this.label,
    this.highlighted = false,
  });
  final IconData icon;
  final String value;
  final String label;
  final bool highlighted;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.soft : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlighted ? AppColors.softBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textMuted,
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
