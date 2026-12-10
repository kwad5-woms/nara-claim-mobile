import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nara_claim_mobile/data/mock_data.dart';
import 'package:nara_claim_mobile/data/models.dart';
import 'package:nara_claim_mobile/screens/claim_form/step_dokumen.dart';
import 'package:nara_claim_mobile/screens/claim_form/step_kerusakan.dart';
import 'package:nara_claim_mobile/screens/claim_form/step_laporan.dart';
import 'package:nara_claim_mobile/state/claims.dart';

const _photo = Attachment(name: 'a.jpg', path: '/tmp/a.jpg', sizeBytes: 1000);

ClaimDraft _completeDraft() => ClaimDraft()
  ..incidentAt = DateTime(2026, 12, 1, 10)
  ..address = 'Jl. Sudirman'
  ..chronology = 'Ditabrak'
  ..areas = ['Depan']
  ..damages = [
    const DamageItem(
      id: 1,
      area: 'Depan',
      part: 'Bumper',
      condition: 'Penyok',
      photos: [_photo],
    ),
  ]
  ..region = 'Tangerang Selatan'
  ..workshop = workshopsByRegion['Tangerang Selatan']!.first
  ..documents = {DocumentType.stnk: _photo, DocumentType.sim: _photo};

void main() {
  group('step validation', () {
    test('laporan requires address and chronology', () {
      expect(
        laporanErrors(ClaimDraft()..incidentAt = DateTime(2026)).keys,
        containsAll(['address', 'chronology']),
      );
      expect(laporanErrors(_completeDraft()), isEmpty);
    });

    test('kerusakan requires an area, a photo per part and a workshop', () {
      expect(kerusakanError(ClaimDraft()), isNotNull);
      final noPhoto = _completeDraft()
        ..damages = [
          const DamageItem(
            id: 1,
            area: 'Depan',
            part: 'Bumper',
            condition: 'Baret',
          ),
        ];
      expect(kerusakanError(noPhoto), contains('foto'));
      expect(kerusakanError(_completeDraft()..workshop = null), isNotNull);
      expect(kerusakanError(_completeDraft()), isNull);
    });

    test('dokumen requires STNK and SIM, police letter optional', () {
      expect(
        dokumenError(ClaimDraft()),
        'STNK dan SIM Pengemudi wajib diunggah.',
      );
      expect(dokumenError(_completeDraft()), isNull);
    });
  });

  group('ClaimsNotifier', () {
    test('submitting a new claim adds it on top as In Progress at Claim Validation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final before = container.read(claimsProvider).length;

      final number = container
          .read(claimsProvider.notifier)
          .submit(_completeDraft());

      final claims = container.read(claimsProvider);
      expect(claims.length, before + 1);
      expect(claims.first.number, number);
      expect(number, matches(RegExp(r'^CLM-\d{4}-\d{4}$')));
      expect(claims.first.status, ClaimStatus.inProgress);
      expect(claims.first.currentStage, ClaimStage.validation);
      expect(claims.first.history.map((h) => h.stage), [
        ClaimStage.report,
        ClaimStage.validation,
      ]);
    });

    test('re-submitting a Revise claim keeps its number and returns it to validation', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final revise = container
          .read(claimsProvider)
          .firstWhere((c) => c.status == ClaimStatus.revise);
      final draft = ClaimDraft.fromClaim(revise)
        ..damages = [
          for (final d in revise.damages) d.copyWith(photos: [_photo]),
        ]
        ..documents = {DocumentType.stnk: _photo, DocumentType.sim: _photo};

      final number = container.read(claimsProvider.notifier).submit(draft);

      final claims = container.read(claimsProvider);
      final updated = claims.firstWhere((c) => c.number == number);
      expect(number, revise.number);
      expect(claims.where((c) => c.number == number), hasLength(1));
      expect(updated.status, ClaimStatus.inProgress);
      expect(updated.currentStage, ClaimStage.validation);
      expect(updated.remarks, isNull);
    });
  });
}
