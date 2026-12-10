import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nara_claim_mobile/main.dart';

/// Renders every screen reachable without camera/map/file plugins on a phone-
/// sized surface, so layout overflows fail the test.
void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting('id');
  });

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  testWidgets('login → beranda → riwayat → profil → detail → wizard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: EClaimApp()));
    await tester.pumpAndSettle();

    // Login validation, then valid login.
    await tapText(tester, 'Masuk');
    expect(
      find.text('Masukkan nomor HP atau email yang valid.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'aditya@email.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'rahasia123');
    await tapText(tester, 'Masuk');

    // Beranda: 4 summary boxes (meeting revision).
    for (final label in ['Total Claim', 'In Progress', 'Close', 'Revise']) {
      expect(find.text(label), findsWidgets);
    }

    await tapText(tester, 'History');
    expect(find.text('Claim History'), findsOneWidget);
    await tapText(tester, 'Revise · 1');
    await tapText(tester, 'Lihat Detail');
    expect(find.text('Klaim perlu diperbaiki'), findsOneWidget);

    // Revise → edit form pre-filled.
    await tapText(tester, 'Perbaiki Data Claim');
    expect(find.text('Perbaiki Claim'), findsOneWidget);
    await tapText(tester, 'Selanjutnya');
    expect(find.text('Informasi kerusakan'), findsOneWidget);
    expect(find.text('Samping Kiri'), findsWidgets);

    // Missing photos block the next step.
    await tapText(tester, 'Selanjutnya');
    expect(find.text('Informasi kerusakan'), findsOneWidget);
    expect(find.text('Ambil minimal 1 foto kerusakan.'), findsWidgets);

    // Kerusakan → Laporan → leave the form → leave the detail screen.
    await tapText(tester, 'Kembali');
    await tapText(tester, 'Kembali');
    expect(find.text('Status Claim'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tapText(tester, 'Profil');
    expect(find.text('AKUN E-CLAIM'), findsOneWidget);
    expect(find.text('aditya@email.com'), findsOneWidget);
    expect(find.text('Aditya Pratama'), findsOneWidget);

    // Profil: switch the registered vehicle via the "Pilih kendaraan" sheet.
    expect(find.text('Toyota Avanza'), findsOneWidget);
    await tapText(tester, 'Ubah');
    expect(find.text('Pilih kendaraan'), findsOneWidget);
    await tapText(tester, 'Honda Brio');
    expect(find.text('Pilih kendaraan'), findsNothing);
    expect(find.text('Honda Brio'), findsOneWidget);
    expect(find.text('Detail Kendaraan'), findsNothing);

    // New claim defaults to that vehicle; empty form shows validation errors.
    await tapText(tester, 'Buat Claim');
    expect(find.text('Laporan kejadian'), findsOneWidget);
    expect(find.text('Honda Brio'), findsOneWidget);
    await tapText(tester, 'Selanjutnya');
    expect(find.text('Kronologi kejadian wajib diisi.'), findsOneWidget);
  });
}
