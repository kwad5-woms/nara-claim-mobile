import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_data.dart';
import '../data/models.dart';

/// Editable form state for the 3 input steps of "Buat Pengajuan Claim".
/// Created fresh for a new claim, or from an existing claim for a Revise.
class ClaimDraft {
  ClaimDraft({Vehicle? vehicle})
    : vehicle = vehicle ?? vehicles.first,
      incidentAt = DateTime.now();

  ClaimDraft.fromClaim(Claim claim)
    : editingNumber = claim.number,
      vehicle = claim.vehicle,
      incidentAt = claim.incidentAt,
      address = claim.address,
      latitude = claim.latitude,
      longitude = claim.longitude,
      incidentType = claim.incidentType,
      thirdParty = claim.thirdParty,
      chronology = claim.chronology,
      areas = {for (final d in claim.damages) d.area}.toList(),
      damages = [...claim.damages],
      region = claim.region,
      workshop = claim.workshop,
      documents = {...claim.documents};

  String? editingNumber;
  Vehicle vehicle;
  DateTime incidentAt;
  String address = '';
  double? latitude;
  double? longitude;
  String incidentType = incidentTypes.first;
  bool thirdParty = false;
  String chronology = '';
  List<String> areas = [];
  List<DamageItem> damages = [];
  String? region;
  Workshop? workshop;
  Map<DocumentType, Attachment> documents = {};
}

final claimsProvider = NotifierProvider<ClaimsNotifier, List<Claim>>(
  ClaimsNotifier.new,
);

class ClaimsNotifier extends Notifier<List<Claim>> {
  @override
  List<Claim> build() => seedClaims();

  /// Submits a new claim, or re-submits a claim under Revise. Returns its number.
  String submit(ClaimDraft draft) {
    final now = DateTime.now();
    final existing = draft.editingNumber == null
        ? null
        : state.firstWhere((c) => c.number == draft.editingNumber);
    final number = existing?.number ?? _nextNumber(now);
    final claim = Claim(
      number: number,
      vehicle: draft.vehicle,
      incidentAt: draft.incidentAt,
      address: draft.address,
      latitude: draft.latitude,
      longitude: draft.longitude,
      incidentType: draft.incidentType,
      thirdParty: draft.thirdParty,
      chronology: draft.chronology,
      damages: draft.damages,
      region: draft.region!,
      workshop: draft.workshop!,
      documents: draft.documents,
      status: ClaimStatus.inProgress,
      // Submitting completes Claim Report and hands the claim to the
      // Validator. A revised claim keeps its original report time.
      history: [
        ...?existing?.history.where((h) => h.stage == ClaimStage.report),
        if (existing == null) StageLog(ClaimStage.report, now),
        StageLog(ClaimStage.validation, now),
      ],
    );
    state = [claim, ...state.where((c) => c.number != number)];
    return number;
  }

  /// `CLM-<year>-<month><claim id>`, e.g. CLM-2026-1205.
  String _nextNumber(DateTime now) =>
      'CLM-${now.year}-${_two(now.month)}${_two(state.length + 1)}';

  static String _two(int n) => n.toString().padLeft(2, '0');
}
