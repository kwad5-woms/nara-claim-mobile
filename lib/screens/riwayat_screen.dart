import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../state/claims.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'claim_detail_screen.dart';

class RiwayatScreen extends ConsumerStatefulWidget {
  const RiwayatScreen({super.key});

  @override
  ConsumerState<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends ConsumerState<RiwayatScreen> {
  ClaimStatus? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final claims = ref.watch(claimsProvider);
    final q = _query.trim().toLowerCase();
    final visible = claims.where((c) {
      final matchesFilter = _filter == null || c.status == _filter;
      final matchesQuery =
          q.isEmpty ||
          c.number.toLowerCase().contains(q) ||
          c.vehicle.plate
              .toLowerCase()
              .replaceAll(' ', '')
              .contains(q.replaceAll(' ', ''));
      return matchesFilter && matchesQuery;
    }).toList();

    Widget chip(String label, ClaimStatus? status) {
      final selected = _filter == status;
      final n = status == null
          ? claims.length
          : claims.where((c) => c.status == status).length;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Material(
          color: selected ? AppColors.primary : AppColors.surface,
          shape: StadiumBorder(
            side: BorderSide(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => setState(() => _filter = status),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Text(
                '$label · $n',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        const TitleBar(title: 'Riwayat klaim', showBack: false),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            children: [
              const PageHeading(
                overline: 'Pusat klaim',
                title: 'Semua pengajuan',
                subtitle: 'Lacak riwayat pengajuan dan status klaim Anda.',
              ),
              const SizedBox(height: 14),
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: const InputDecoration(
                  hintText: 'Cari nomor klaim atau nomor polisi',
                  prefixIcon: Icon(Icons.search, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    chip('Semua', null),
                    for (final s in ClaimStatus.values) chip(s.label, s),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (visible.isEmpty)
                const AppCard(
                  padding: EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.description_outlined,
                        size: 36,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Belum ada pengajuan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tidak ada pengajuan yang cocok.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              for (final claim in visible) ...[
                ClaimCard(
                  claim: claim,
                  onTap: () => openClaimDetail(context, claim.number),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
