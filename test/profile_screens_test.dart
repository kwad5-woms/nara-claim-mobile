import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nara_claim_mobile/screens/profile/informasi_pribadi_screen.dart';
import 'package:nara_claim_mobile/state/account.dart';
import 'package:nara_claim_mobile/theme/app_theme.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextFormField),
  );

  testWidgets('Informasi Pribadi: save profile, add, view and edit vehicle', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(),
          home: const InformasiPribadiScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Personal data: invalid NIK blocks saving, valid data is stored.
    await tester.enterText(field('NIK *'), '12345');
    await tapText(tester, 'Simpan Perubahan');
    expect(find.text('NIK harus 16 digit angka.'), findsOneWidget);
    await tester.enterText(field('NIK *'), '3271010101010001');
    await tester.enterText(field('Nama Lengkap *'), 'Bagas Mahendra');
    await tapText(tester, 'Simpan Perubahan');
    expect(container.read(profileProvider).name, 'Bagas Mahendra');
    expect(container.read(profileProvider).firstName, 'Bagas');
    expect(find.text('Informasi pribadi berhasil disimpan.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the snackbar go
    await tester.pumpAndSettle();

    // Registered vehicles section.
    expect(find.text('2 kendaraan terdaftar'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);

    // Add a vehicle: required fields and ownership are validated.
    await tapText(tester, 'Tambah Kendaraan');
    await tapText(tester, 'Simpan Kendaraan');
    expect(find.text('Merek dan Model wajib diisi.'), findsOneWidget);
    expect(find.text('Status kepemilikan wajib dipilih.'), findsOneWidget);
    await tester.enterText(field('Merek dan Model *'), 'Honda CR-V Turbo');
    await tester.enterText(field('Nomor Polisi *'), 'b 1829 bgm');
    await tester.enterText(field('Tahun Kendaraan *'), '2023');
    await tester.enterText(field('Warna *'), 'Hitam');
    await tapText(tester, 'Pilih status kepemilikan');
    await tapText(tester, 'Perusahaan');
    await tapText(tester, 'Simpan Kendaraan');
    expect(find.text('3 kendaraan terdaftar'), findsOneWidget);
    expect(find.text('B 1829 BGM  ·  2023  ·  Hitam'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the snackbar go
    await tester.pumpAndSettle();

    // View the new vehicle, then edit it from the detail screen.
    await tapText(tester, 'Honda CR-V Turbo');
    expect(find.text('Detail Kendaraan'), findsOneWidget);
    expect(find.text('Perusahaan'), findsOneWidget);
    expect(find.text('Nomor Rangka'), findsOneWidget);
    await tapText(tester, 'Edit Kendaraan');
    expect(find.text('Warna *'), findsOneWidget); // form is open
    await tester.enterText(field('Warna *'), 'Putih');
    await tapText(tester, 'Simpan Kendaraan');
    expect(find.text('Putih'), findsOneWidget);
    expect(container.read(vehiclesProvider), hasLength(3));
  });
}
