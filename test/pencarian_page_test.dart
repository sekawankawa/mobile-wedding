import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_wedding_planning_system/ui/pencarian/detail_layanan_page.dart';
import 'package:smart_wedding_planning_system/ui/pencarian/pencarian_page.dart';

void main() {
  Widget buildTestApp(Widget child) {
    return MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(size: Size(360, 800)),
        child: child,
      ),
    );
  }

  testWidgets('Menampilkan validasi jika form pencarian kosong', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestApp(const PencarianPage()));
    await tester.pumpAndSettle();

    final searchButton = find.byKey(
      const ValueKey('search_recommendations_button'),
    );
    await tester.ensureVisible(searchButton);
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    expect(find.text('Anggaran wajib diisi'), findsOneWidget);
    expect(find.text('Tema pernikahan wajib dipilih'), findsOneWidget);
    expect(find.text('Jumlah tamu wajib diisi'), findsOneWidget);
    expect(find.text('Venue wajib dipilih'), findsOneWidget);
  });

  testWidgets('Menolak jumlah tamu nol atau non-positif', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(buildTestApp(const PencarianPage()));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('budget_field')),
      '50000000',
    );
    await tester.pump();
    expect(find.text('50.000.000'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('guest_field')), '0');

    final searchButton = find.byKey(
      const ValueKey('search_recommendations_button'),
    );
    await tester.ensureVisible(searchButton);
    await tester.tap(searchButton);
    await tester.pumpAndSettle();

    expect(find.text('Jumlah tamu harus angka positif'), findsOneWidget);
  });

  testWidgets(
    'Menampilkan rekomendasi sesuai 4 kriteria dan membuka Detail Layanan',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: PencarianPage()),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('budget_field')),
        '50000000',
      );
      await tester.enterText(find.byKey(const ValueKey('guest_field')), '100');

      await tester.tap(find.byKey(const ValueKey('theme_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modern').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('venue_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rumah').last);
      await tester.pumpAndSettle();

      final searchButton = find.byKey(
        const ValueKey('search_recommendations_button'),
      );
      await tester.ensureVisible(searchButton);
      await tester.tap(searchButton);
      await tester.pumpAndSettle();

      expect(find.text('Intimate Modern Home'), findsOneWidget);
      expect(
        find.textContaining('Serasi Wedding Studio'),
        findsOneWidget,
      );
      expect(find.text('Rp38.000.000'), findsOneWidget);
      expect(find.text('Preview data lokal'), findsOneWidget);

      final detailButton = find.widgetWithText(ElevatedButton, 'Lihat Detail');
      await tester.ensureVisible(detailButton);
      await tester.tap(detailButton);
      await tester.pumpAndSettle();

      expect(find.byType(DetailLayananPage), findsOneWidget);
      expect(find.text('Intimate Modern Home'), findsOneWidget);
    },
  );

  testWidgets(
    'Menampilkan rekomendasi pada layar mobile 360x800 tanpa overflow dan menangani hasil kosong',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(buildTestApp(const PencarianPage()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('budget_field')),
        '50000000',
      );
      await tester.enterText(find.byKey(const ValueKey('guest_field')), '100');

      await tester.tap(find.byKey(const ValueKey('theme_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modern').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('venue_dropdown')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rumah').last);
      await tester.pumpAndSettle();

      final searchButton = find.byKey(
        const ValueKey('search_recommendations_button'),
      );
      await tester.ensureVisible(searchButton);
      await tester.tap(searchButton);
      await tester.pumpAndSettle();

      expect(find.text('Intimate Modern Home'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Lihat Detail'), findsOneWidget);

      // Uji anggaran terlalu rendah sehingga hasil kosong.
      await tester.ensureVisible(find.byKey(const ValueKey('budget_field')));
      await tester.enterText(
        find.byKey(const ValueKey('budget_field')),
        '10000000',
      );
      await tester.ensureVisible(searchButton);
      await tester.tap(searchButton);
      await tester.pumpAndSettle();

      expect(find.text('Belum ada paket yang sesuai'), findsOneWidget);
    },
  );
}
