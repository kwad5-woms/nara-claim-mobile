import 'models.dart';

// Master data — follows the Figma Make prototype (detail kerusakan) and the
// 10 Dec 2026 meeting. Replace with API calls once the backend exists.

const incidentTypes = [
  'Tergelincir',
  'Ditabrak',
  'Menabrak',
  'Dicuri/Hilang',
  'Total Loss',
];

const damageParts = <String, List<String>>{
  'Depan': ['Bumper', 'Lampu', 'Ban', 'Velg'],
  'Belakang': ['Bumper', 'Lampu', 'Ban', 'Velg'],
  'Samping Kiri': ['Pintu', 'Ban', 'Velg', 'Lampu'],
  'Samping Kanan': ['Pintu', 'Ban', 'Velg', 'Lampu'],
  'Atap': ['Atap', 'Lampu'],
  'Lainnya': ['Pintu', 'Bumper', 'Ban', 'Velg', 'Lampu'],
};

const damageConditions = ['Baret', 'Penyok', 'Lepas', 'Pecah'];

const workshopsByRegion = <String, List<Workshop>>{
  'Jakarta Pusat': [
    Workshop(
      name: 'Bengkel AutoCare Sudirman',
      address: 'Jl. Jend. Sudirman No. 45, Jakarta Pusat',
    ),
    Workshop(
      name: 'Bengkel Mitra Kemayoran',
      address: 'Jl. Benyamin Sueb No. 12, Kemayoran',
    ),
  ],
  'Jakarta Selatan': [
    Workshop(
      name: 'Bengkel AutoCare Cilandak',
      address: 'Jl. TB Simatupang No. 8, Cilandak',
    ),
    Workshop(
      name: 'Bengkel Mitra Pancoran',
      address: 'Jl. Pasar Minggu No. 21, Pancoran',
    ),
  ],
  'Tangerang Selatan': [
    Workshop(
      name: 'Bengkel AutoCare BSD',
      address: 'Jl. Pahlawan Seribu, BSD City, Tangerang Selatan',
    ),
    Workshop(
      name: 'Bengkel Mitra Alam Sutera',
      address: 'Jl. Alam Sutera Boulevard No. 3, Tangerang Selatan',
    ),
  ],
};

const vehicles = [
  Vehicle(
    id: 'v1',
    name: 'Toyota Avanza',
    plate: 'B 1234 KZ',
    year: 2022,
    color: 'Hitam',
    ownership: Ownership.pribadi,
    policyNumber: '1234567890',
  ),
  Vehicle(
    id: 'v2',
    name: 'Honda Brio',
    plate: 'B 5678 XY',
    year: 2021,
    color: 'Putih',
    ownership: Ownership.keluarga,
    policyNumber: '9876543210',
  ),
];

const currentUser = UserProfile(
  name: 'Aditya Pratama',
  phone: '081234567890',
  email: 'aditya.pratama@email.com',
  nik: '3674012304900001',
  address: 'Jl. Pahlawan Seribu No. 12, RT 03/RW 05',
  province: 'Banten',
  city: 'Tangerang Selatan',
  district: 'Serpong',
  postalCode: '15310',
);

List<Claim> seedClaims() {
  final avanza = vehicles[0];
  final bsd = workshopsByRegion['Tangerang Selatan']![0];
  DamageItem dmg(int id, String area, String part, String condition) =>
      DamageItem(id: id, area: area, part: part, condition: condition);

  return [
    Claim(
      number: 'CLM-2026-1201',
      vehicle: avanza,
      incidentAt: DateTime(2026, 12, 8, 14, 30),
      address: 'Jl. Sudirman No. 123, Jakarta',
      latitude: -6.2088,
      longitude: 106.8456,
      incidentType: 'Ditabrak',
      thirdParty: true,
      chronology: 'Kendaraan ditabrak dari depan saat berhenti di lampu merah.',
      damages: [dmg(1, 'Depan', 'Bumper', 'Penyok')],
      region: 'Tangerang Selatan',
      workshop: bsd,
      documents: const {},
      status: ClaimStatus.inProgress,
      history: [
        StageLog(ClaimStage.report, DateTime(2026, 12, 8, 15, 0)),
        StageLog(ClaimStage.validation, DateTime(2026, 12, 8, 16, 20)),
      ],
    ),
    Claim(
      number: 'CLM-2026-1202',
      vehicle: avanza,
      incidentAt: DateTime(2026, 12, 5, 9, 15),
      address: 'Jl. MH Thamrin No. 10, Jakarta',
      incidentType: 'Tergelincir',
      thirdParty: false,
      chronology: 'Mobil tergelincir saat hujan dan menabrak pembatas jalan.',
      damages: [
        dmg(2, 'Samping Kiri', 'Pintu', 'Baret'),
        dmg(3, 'Depan', 'Lampu', 'Pecah'),
      ],
      region: 'Jakarta Pusat',
      workshop: workshopsByRegion['Jakarta Pusat']![0],
      documents: const {},
      status: ClaimStatus.revise,
      remarks: 'Foto kerusakan pintu kiri buram. Mohon ambil ulang foto dengan pencahayaan cukup.',
      history: [
        StageLog(ClaimStage.report, DateTime(2026, 12, 5, 10, 0)),
        StageLog(ClaimStage.validation, DateTime(2026, 12, 5, 13, 45)),
      ],
    ),
    Claim(
      number: 'CLM-2026-1103',
      vehicle: avanza,
      incidentAt: DateTime(2026, 11, 18, 19, 0),
      address: 'Jl. Gatot Subroto No. 5, Jakarta',
      incidentType: 'Menabrak',
      thirdParty: true,
      chronology: 'Menabrak kendaraan di depan karena rem mendadak.',
      damages: [dmg(4, 'Depan', 'Bumper', 'Penyok')],
      region: 'Jakarta Selatan',
      workshop: workshopsByRegion['Jakarta Selatan']![0],
      documents: const {},
      status: ClaimStatus.inProgress,
      history: [
        StageLog(ClaimStage.report, DateTime(2026, 11, 18, 20, 0)),
        StageLog(ClaimStage.validation, DateTime(2026, 11, 19, 9, 0)),
        StageLog(ClaimStage.approval, DateTime(2026, 11, 20, 11, 30)),
      ],
    ),
    Claim(
      number: 'CLM-2026-1004',
      vehicle: avanza,
      incidentAt: DateTime(2026, 10, 4, 8, 0),
      address: 'Jl. Pahlawan Seribu, Tangerang Selatan',
      incidentType: 'Ditabrak',
      thirdParty: true,
      chronology: 'Ditabrak motor dari samping kanan.',
      damages: [dmg(5, 'Samping Kanan', 'Pintu', 'Penyok')],
      region: 'Tangerang Selatan',
      workshop: bsd,
      documents: const {},
      status: ClaimStatus.close,
      history: [
        StageLog(ClaimStage.report, DateTime(2026, 10, 4, 9, 0)),
        StageLog(ClaimStage.validation, DateTime(2026, 10, 4, 14, 0)),
        StageLog(ClaimStage.approval, DateTime(2026, 10, 5, 10, 0)),
        StageLog(ClaimStage.spk, DateTime(2026, 10, 5, 15, 0)),
        StageLog(ClaimStage.workshopProgress, DateTime(2026, 10, 7, 8, 0)),
        StageLog(ClaimStage.workshopFinish, DateTime(2026, 10, 12, 16, 0)),
        StageLog(ClaimStage.close, DateTime(2026, 10, 13, 10, 0)),
      ],
    ),
    Claim(
      number: 'CLM-2026-0905',
      vehicle: avanza,
      incidentAt: DateTime(2026, 9, 9, 22, 0),
      address: 'Jl. Raya Bogor KM 20, Jakarta Timur',
      incidentType: 'Dicuri/Hilang',
      thirdParty: false,
      chronology: 'Spion kiri hilang saat parkir.',
      damages: [dmg(6, 'Samping Kiri', 'Pintu', 'Lepas')],
      region: 'Jakarta Selatan',
      workshop: workshopsByRegion['Jakarta Selatan']![1],
      documents: const {},
      status: ClaimStatus.rejected,
      remarks: 'Kerusakan tidak termasuk dalam cakupan polis.',
      history: [
        StageLog(ClaimStage.report, DateTime(2026, 9, 9, 23, 0)),
        StageLog(ClaimStage.validation, DateTime(2026, 9, 10, 10, 0)),
      ],
    ),
  ];
}
