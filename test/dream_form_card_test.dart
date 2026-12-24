import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_wedding_planning_system/ui/rencana/dream_form_card.dart';

void main() {
  Widget app(Widget child) => MaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );

  void mobile(WidgetTester tester) {
    tester.view.physicalSize = const Size(360, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('Validasi muncul jika form impian kosong', (tester) async {
    mobile(tester);
    await tester.pumpWidget(app(const DreamFormCard()));
    await tester.pumpAndSettle();

    final save = find.byKey(const ValueKey('save_dream_button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Anggaran wajib diisi'), findsOneWidget);
    expect(find.text('Tema pernikahan wajib dipilih'), findsOneWidget);
    expect(find.text('Jumlah tamu wajib diisi'), findsOneWidget);
    expect(find.text('Venue wajib dipilih'), findsOneWidget);
  });

  testWidgets('Menolak jumlah tamu nol dan memformat anggaran', (tester) async {
    mobile(tester);
    await tester.pumpWidget(app(const DreamFormCard()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('budget_field')),
      '50000000',
    );
    await tester.pump();
    expect(find.text('50.000.000'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('guest_field')), '0');
    final save = find.byKey(const ValueKey('save_dream_button'));
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(find.text('Jumlah tamu harus angka positif'), findsOneWidget);
  });
}
