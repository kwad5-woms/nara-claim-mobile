import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nara_claim_mobile/widgets/common.dart';

void main() {
  testWidgets('top notice shows top-right, taps through, auto-hides', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var tapped = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => showTopNotice(
              Overlay.of(context),
              title: 'Klaim berhasil dikirim',
              message: 'CLM202612100006 · Ketuk untuk lihat progres',
              onTap: () => tapped++,
            ),
            child: const Text('kirim'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('kirim'));
    await tester.pumpAndSettle();
    final box = tester.getRect(find.text('Klaim berhasil dikirim'));
    expect(box.right, greaterThan(390 / 2));
    expect(box.top, lessThan(100));

    await tester.tap(find.text('Klaim berhasil dikirim'));
    await tester.pump();
    expect(tapped, 1);
    expect(find.text('Klaim berhasil dikirim'), findsNothing);

    await tester.tap(find.text('kirim'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Klaim berhasil dikirim'), findsNothing);
  });
}
