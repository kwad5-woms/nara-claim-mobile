/// Status of a claim as the customer sees it. Labels follow the 10 Dec 2026
/// meeting (Figma had "Dalam Proses" / "Selesai"; Revise is new).
enum ClaimStatus {
  inProgress('In Progress'),
  revise('Revise'),
  close('Close'),
  rejected('Rejected');

  const ClaimStatus(this.label);
  final String label;
}

/// Process stages shown in the "Tahapan proses" timeline.
enum ClaimStage {
  report('Claim Report'),
  validation('Claim Validation'),
  approval('Claim Approval'),
  spk('Surat Perintah Kerja (SPK)'),
  workshopProgress('Workshop Progress'),
  workshopFinish('Workshop Finish'),
  close('Close Claim');

  const ClaimStage(this.label);
  final String label;
}

enum DocumentType {
  stnk('STNK', required: true),
  sim('SIM Pengemudi', required: true),
  police('Surat Keterangan Kepolisian', required: false);

  const DocumentType(this.label, {required this.required});
  final String label;
  final bool required;
}

enum Ownership {
  pribadi('Pribadi'),
  keluarga('Keluarga'),
  perusahaan('Perusahaan');

  const Ownership(this.label);
  final String label;
}

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.plate,
    required this.year,
    required this.color,
    required this.ownership,
    this.policyNumber,
    this.chassisNumber,
    this.engineNumber,
  });
  final String id;

  /// Merek dan model, e.g. "Toyota Avanza".
  final String name;
  final String plate;
  final int year;
  final String color;
  final Ownership ownership;

  /// Set by the insurer; empty for a vehicle the customer just added.
  final String? policyNumber;
  final String? chassisNumber;
  final String? engineNumber;

  String get policyLabel => policyNumber ?? '-';
}

class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.nik,
    required this.address,
    required this.province,
    required this.city,
    required this.district,
    required this.postalCode,
  });
  final String name;
  final String phone;
  final String email;
  final String nik;
  final String address;
  final String province;
  final String city;
  final String district;
  final String postalCode;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  UserProfile copyWith({String? phone, String? email}) => UserProfile(
    name: name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    nik: nik,
    address: address,
    province: province,
    city: city,
    district: district,
    postalCode: postalCode,
  );
}

class Workshop {
  const Workshop({required this.name, required this.address});
  final String name;
  final String address;
}

/// A local file attached to a claim (photo or document).
class Attachment {
  const Attachment({
    required this.name,
    required this.path,
    required this.sizeBytes,
  });
  final String name;
  final String path;
  final int sizeBytes;

  bool get isPdf => name.toLowerCase().endsWith('.pdf');
  String get sizeLabel =>
      '${(sizeBytes / 1024 / 1024).toStringAsFixed(2).replaceAll('.', ',')} MB';
}

class DamageItem {
  const DamageItem({
    required this.id,
    required this.area,
    required this.part,
    required this.condition,
    this.photos = const [],
  });
  final int id;
  final String area;
  final String part;
  final String condition;
  final List<Attachment> photos;

  DamageItem copyWith({
    String? part,
    String? condition,
    List<Attachment>? photos,
  }) => DamageItem(
    id: id,
    area: area,
    part: part ?? this.part,
    condition: condition ?? this.condition,
    photos: photos ?? this.photos,
  );
}

class StageLog {
  const StageLog(this.stage, this.at);
  final ClaimStage stage;
  final DateTime at;
}

class Claim {
  const Claim({
    required this.number,
    required this.vehicle,
    required this.incidentAt,
    required this.address,
    required this.incidentType,
    required this.thirdParty,
    required this.chronology,
    required this.damages,
    required this.region,
    required this.workshop,
    required this.documents,
    required this.status,
    required this.history,
    this.latitude,
    this.longitude,
    this.remarks,
  });

  final String number;
  final Vehicle vehicle;
  final DateTime incidentAt;
  final String address;
  final double? latitude;
  final double? longitude;
  final String incidentType;
  final bool thirdParty;
  final String chronology;
  final List<DamageItem> damages;
  final String region;
  final Workshop workshop;
  final Map<DocumentType, Attachment> documents;
  final ClaimStatus status;

  /// Completed stages in order; the stage after the last one is "in progress".
  final List<StageLog> history;

  /// Note from Validator / PIC Insurance (shown for Revise and Rejected).
  final String? remarks;

  DateTime get submittedAt => history.first.at;
  ClaimStage get currentStage => history.last.stage;
}
