import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models.dart';
import '../../state/account.dart';
import '../../state/claims.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';
import '../claim_detail_screen.dart';
import 'step_dokumen.dart';
import 'step_kerusakan.dart';
import 'step_laporan.dart';

/// "Buat Pengajuan Claim" wizard: Laporan Kejadian → Informasi Kerusakan →
/// Unggah Dokumen, then Status Claim. With [editing] it re-opens a claim under
/// Revise so the customer can fix and re-submit it.
class ClaimFormScreen extends ConsumerStatefulWidget {
  const ClaimFormScreen({super.key, this.editing});
  final Claim? editing;

  @override
  ConsumerState<ClaimFormScreen> createState() => _ClaimFormScreenState();
}

class _ClaimFormScreenState extends ConsumerState<ClaimFormScreen> {
  late final ClaimDraft _draft = widget.editing == null
      ? ClaimDraft(vehicle: ref.read(selectedVehicleProvider))
      : ClaimDraft.fromClaim(widget.editing!);
  final _scroll = ScrollController();
  int _step = 0;
  bool _showErrors = false;

  static const _headings = [
    ('Laporan kejadian', 'Lengkapi informasi kendaraan dan detail kejadian.'),
    (
      'Informasi kerusakan',
      'Pilih semua area yang rusak, lalu lengkapi detailnya.',
    ),
    ('Unggah dokumen', 'Siapkan dokumen pendukung.'),
  ];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _stepValid => switch (_step) {
    0 => laporanErrors(_draft).isEmpty,
    1 => kerusakanError(_draft) == null,
    _ => dokumenError(_draft) == null,
  };

  void _next() {
    FocusScope.of(context).unfocus();
    if (!_stepValid) {
      setState(() => _showErrors = true);
      return;
    }
    if (_step < 2) {
      setState(() {
        _step++;
        _showErrors = false;
      });
      _scroll.jumpTo(0);
      return;
    }
    final number = ref.read(claimsProvider.notifier).submit(_draft);
    final nav = Navigator.of(context);
    final resubmitted = widget.editing != null;
    nav.popUntil((r) => r.isFirst);
    showTopNotice(
      nav.overlay!,
      title: resubmitted
          ? 'Klaim berhasil dikirim ulang'
          : 'Klaim berhasil dikirim',
      message: '$number · Ketuk untuk lihat progres',
      onTap: () => nav.push(
        MaterialPageRoute(builder: (_) => ClaimDetailScreen(number: number)),
      ),
    );
  }

  void _back() {
    if (_step == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _step--;
        _showErrors = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = _headings[_step];
    void changed() => setState(() {});
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              TitleBar(
                title: widget.editing == null
                    ? 'Buat Pengajuan Claim'
                    : 'Perbaiki Claim',
                onBack: _back,
              ),
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  children: [
                    ClaimStepper(current: _step),
                    const SizedBox(height: 11),
                    PageHeading(title: title, subtitle: subtitle),
                    if (widget.editing?.remarks case final remarks?) ...[
                      const SizedBox(height: 11),
                      AppCard(
                        color: statusColors(ClaimStatus.revise).bg,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(
                                text: 'Catatan Validator: ',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: remarks),
                            ],
                          ),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    const SizedBox(height: 11),
                    switch (_step) {
                      0 => StepLaporan(
                        draft: _draft,
                        showErrors: _showErrors,
                        onChanged: changed,
                      ),
                      1 => StepKerusakan(
                        draft: _draft,
                        showErrors: _showErrors,
                        onChanged: changed,
                      ),
                      _ => StepDokumen(
                        draft: _draft,
                        showErrors: _showErrors,
                        onChanged: changed,
                      ),
                    },
                    const SizedBox(height: 8),
                    const Text(
                      '* Wajib diisi',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              BottomActionBar(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_showErrors && !_stepValid)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Lengkapi data yang ditandai merah terlebih dahulu.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    Row(
                      children: [
                        SizedBox(
                          width: 102,
                          child: SecondaryButton(
                            label: 'Kembali',
                            onPressed: _back,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            label: _step == 2
                                ? (widget.editing == null
                                      ? 'Kirim Pengajuan'
                                      : 'Kirim Ulang')
                                : 'Selanjutnya',
                            icon: Icons.chevron_right,
                            onPressed: _next,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
