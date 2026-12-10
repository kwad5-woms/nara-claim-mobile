import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../state/claims.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'attachment_preview_screen.dart';
import 'claim_form/claim_form_screen.dart';

void openClaimDetail(BuildContext context, String number) => Navigator.of(
  context,
).push(MaterialPageRoute(builder: (_) => ClaimDetailScreen(number: number)));

/// "Status Claim" — shown right after submitting (with the wizard stepper)
/// and when opening a claim from Beranda/Riwayat.
class ClaimDetailScreen extends ConsumerWidget {
  const ClaimDetailScreen({
    super.key,
    required this.number,
    this.justSubmitted = false,
  });
  final String number;
  final bool justSubmitted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claim = ref
        .watch(claimsProvider)
        .firstWhere((c) => c.number == number);
    void backHome() => Navigator.of(context).popUntil((r) => r.isFirst);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TitleBar(
              title: 'Status Claim',
              onBack: justSubmitted ? backHome : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                children: [
                  if (justSubmitted) ...[
                    const ClaimStepper(current: 3),
                    const SizedBox(height: 11),
                  ],
                  _StatusBanner(claim: claim),
                  const SizedBox(height: 11),
                  _DetailCard(claim: claim),
                  const SizedBox(height: 11),
                  _DamageCard(claim: claim),
                  const SizedBox(height: 11),
                  _DocumentsCard(claim: claim),
                  const SizedBox(height: 11),
                  _Timeline(claim: claim),
                ],
              ),
            ),
            if (justSubmitted)
              BottomActionBar(
                child: PrimaryButton(
                  label: 'Kembali ke Beranda',
                  icon: Icons.home_outlined,
                  onPressed: backHome,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.claim});
  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final (
      IconData icon,
      Color bg,
      Color fg,
      String title,
      String body,
    ) = switch (claim.status) {
      ClaimStatus.inProgress => (
        Icons.check,
        AppColors.successSoft,
        AppColors.success,
        'Klaim Anda sedang diproses',
        'Perkembangan klaim akan muncul di aplikasi ini.',
      ),
      ClaimStatus.revise => (
        Icons.edit_note,
        statusColors(ClaimStatus.revise).bg,
        statusColors(ClaimStatus.revise).fg,
        'Klaim perlu diperbaiki',
        'Perbaiki data sesuai catatan Validator, lalu kirim ulang.',
      ),
      ClaimStatus.close => (
        Icons.verified_outlined,
        AppColors.successSoft,
        AppColors.success,
        'Klaim selesai',
        'Perbaikan kendaraan telah selesai dan klaim ditutup.',
      ),
      ClaimStatus.rejected => (
        Icons.block,
        statusColors(ClaimStatus.rejected).bg,
        AppColors.error,
        'Klaim ditolak',
        'Klaim tidak dapat diproses lebih lanjut.',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: fg.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: fg, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      body,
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
          if (claim.remarks != null) ...[
            const SizedBox(height: 10),
            AppCard(
              padding: const EdgeInsets.all(10),
              radius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Catatan Validator',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(claim.remarks!, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
          ],
          if (claim.status == ClaimStatus.revise) ...[
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Perbaiki Data Claim',
              leadingIcon: Icons.edit_outlined,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ClaimFormScreen(editing: claim),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.icon, this.title);
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppColors.accent),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
      ],
    ),
  );
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.claim});
  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('No. Claim', claim.number),
      ('Kendaraan', claim.vehicle.name),
      ('No. Polisi', claim.vehicle.plate),
      ('No. Polis', claim.vehicle.policyNumber),
      ('Tanggal', dateTimeFmt.format(claim.incidentAt)),
      (
        'Kejadian',
        '${claim.incidentType}${claim.thirdParty ? ' · Pihak Ketiga' : ''}',
      ),
      ('Lokasi', claim.address),
      ('Bengkel', '${claim.workshop.name}, ${claim.region}'),
      ('Panel Rusak', {for (final d in claim.damages) d.area}.join(', ')),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle(Icons.description_outlined, 'Detail klaim'),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 92,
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          const Text(
            'Kronologi',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 2),
          Text(claim.chronology, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}

class _DamageCard extends StatelessWidget {
  const _DamageCard({required this.claim});
  final Claim claim;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CardTitle(Icons.car_crash_outlined, 'Detail kerusakan'),
        for (final d in claim.damages) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: d.area,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: '  ·  ${d.part}  ·  ${d.condition}'),
                    ],
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 8),
                if (d.photos.isEmpty)
                  const Text(
                    'Foto tersimpan di server.',
                    style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final (i, p) in d.photos.indexed)
                        PhotoThumb(
                          attachment: p,
                          onTap: () => openAttachment(
                            context,
                            'Foto ${i + 1} · ${d.part} ${d.area}',
                            p,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    ),
  );
}

class _DocumentsCard extends StatelessWidget {
  const _DocumentsCard({required this.claim});
  final Claim claim;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _CardTitle(Icons.folder_outlined, 'Dokumen'),
        if (claim.documents.isEmpty)
          const Text(
            'Dokumen tersimpan di server.',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        for (final MapEntry(key: type, value: file) in claim.documents.entries)
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            leading: Icon(
              file.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
              color: AppColors.accent,
            ),
            title: Text(
              type.label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(file.name, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                openAttachment(context, 'Pratinjau ${type.label}', file),
          ),
      ],
    ),
  );
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.claim});
  final Claim claim;

  @override
  Widget build(BuildContext context) {
    final reached = {for (final h in claim.history) h.stage: h.at};
    final closed = claim.status == ClaimStatus.close;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardTitle(Icons.schedule, 'Tahapan proses'),
          for (final stage in ClaimStage.values)
            _stageRow(
              stage,
              reached[stage],
              isCurrent: stage == claim.currentStage && !closed,
              isLast: stage == ClaimStage.values.last,
            ),
        ],
      ),
    );
  }

  Widget _stageRow(
    ClaimStage stage,
    DateTime? at, {
    required bool isCurrent,
    required bool isLast,
  }) {
    final done = at != null && !isCurrent;
    final badge = switch ((done, isCurrent, claim.status)) {
      (true, _, _) => const Pill(
        text: 'Completed',
        bg: AppColors.successSoft,
        fg: AppColors.success,
      ),
      (_, true, ClaimStatus.revise) => StatusBadge(claim.status),
      (_, true, ClaimStatus.rejected) => StatusBadge(claim.status),
      (_, true, _) => const Pill(
        text: 'In Progress',
        bg: AppColors.soft,
        fg: AppColors.accent,
      ),
      _ => null,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: 16,
                height: 16,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done ? AppColors.primary : AppColors.surface,
                  border: Border.all(
                    color: done || isCurrent
                        ? AppColors.primary
                        : AppColors.checkboxBorder,
                    width: 1.5,
                  ),
                ),
                child: done ? const Icon(Icons.check, size: 11) : null,
              ),
              if (!isLast)
                Expanded(child: Container(width: 1.5, color: AppColors.border)),
            ],
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stage.label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: at != null
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: at != null ? AppColors.text : AppColors.textMuted,
                    ),
                  ),
                  if (at != null)
                    Text(
                      stageTimeFmt.format(at),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ),
          ),
          ?badge,
        ],
      ),
    );
  }
}

/// Square photo thumbnail from a local file.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({
    super.key,
    required this.attachment,
    required this.onTap,
    this.onRemove,
    this.size = 72,
  });
  final Attachment attachment;
  final VoidCallback onTap;
  final VoidCallback? onRemove;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.file(
              File(attachment.path),
              fit: BoxFit.cover,
              cacheWidth: 240,
            ),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: 3,
            right: 3,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: const BoxDecoration(
                  color: AppColors.text,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 13, color: Colors.white),
              ),
            ),
          ),
      ],
    ),
  );
}
