import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nephora_app/authentication/login_page.dart';
import 'package:nephora_app/dashboard/dashboard_page.dart';
import 'package:nephora_app/main.dart';
import 'package:nephora_app/pantau_hd/pantau_hd_page.dart';
import 'package:nephora_app/riwayat_hd/riwayat_hd_page.dart';
import 'package:nephora_app/setelan/setelan_page.dart';
import 'package:nephora_app/splash_screen/splash_screen_2.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Login page renders cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginPage()));

    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Nomor Rekam Medis'), findsOneWidget);
    expect(find.text('Kata Sandi'), findsOneWidget);
    expect(find.text('Lupa Kata Sandi?'), findsOneWidget);
  });

  testWidgets(
    'Dashboard shows 50% initially and 100% when all 4 missions done',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: DashboardPage())),
      );
      await tester.pumpAndSettle();

      expect(find.text('2/4 Selesai'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Minum sesuai target cairan'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Catat tekanan darah'));
      await tester.pumpAndSettle();
      expect(find.text('3/4 Selesai'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);

      await tester.tap(find.text('Minum sesuai target cairan'));
      await tester.pumpAndSettle();
      expect(find.text('4/4 Selesai'), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    },
  );

  testWidgets('PantauHD switches year/month dropdowns and updates AI summary', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PantauHdPage()));
    await tester.pumpAndSettle();

    expect(find.text('PantauHD'), findsOneWidget);
    expect(find.text('2026'), findsOneWidget);
    expect(find.text('Februari'), findsOneWidget);
    expect(find.text('Bulan Februari 2026'), findsOneWidget);
    expect(find.text('Ringkasan AI'), findsOneWidget);
    expect(find.text('Faktor Pendukung'), findsOneWidget);
    expect(find.text('Faktor Penghambat'), findsOneWidget);
    expect(find.text('Perlu Diperhatikan'), findsOneWidget);

    await tester.tap(find.text('Februari'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agustus').last);
    await tester.pumpAndSettle();

    expect(find.text('Bulan Agustus 2026'), findsOneWidget);

    await tester.tap(find.text('Agustus'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desember').last);
    await tester.pumpAndSettle();

    expect(find.text('Data Belum Lengkap'), findsOneWidget);
    expect(find.text('Ringkasan AI'), findsNothing);
  });

  testWidgets('Riwayat HD filters sessions and shows an empty December 2026', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(420, 914);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: RiwayatHdPage()));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat HD'), findsOneWidget);
    expect(find.text('Januari'), findsWidgets);
    expect(find.text('HD #09'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);

    Future<void> selectMonth(String month) async {
      await tester.tap(find.byType(DropdownButton<String>).last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text(month),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text(month).last);
      await tester.pumpAndSettle();
    }

    const expectedMonths = {
      'Februari': ['26', '17'],
      'Maret': ['30', '26'],
      'April': ['27', '35'],
      'Mei': ['28', '44'],
      'Juni': ['25', '53'],
      'Juli': ['27', '62'],
      'Agustus': ['31', '71'],
    };

    for (final entry in expectedMonths.entries) {
      await selectMonth(entry.key);
      expect(find.text(entry.value[0]).first, findsOneWidget);
      expect(
        find.text('HD #${entry.value[1].padLeft(2, '0')}'),
        findsOneWidget,
      );
    }

    await selectMonth('September');

    expect(find.text('September'), findsWidgets);
    expect(find.text('HD #80'), findsOneWidget);
    expect(find.text('Data Belum Lengkap'), findsNothing);

    await selectMonth('Desember');

    expect(find.text('Desember'), findsOneWidget);
    expect(find.text('Data Belum Lengkap'), findsOneWidget);
    expect(find.text('HD #09'), findsNothing);

    await selectMonth('Oktober');
    expect(find.text('HD #89'), findsOneWidget);

    await selectMonth('November');
    expect(find.text('HD #98'), findsOneWidget);

    await tester.tap(find.byType(DropdownButton<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2025').last);
    await tester.pumpAndSettle();
    await selectMonth('Januari');

    expect(find.text('HD #09'), findsOneWidget);
    expect(find.text('Data Belum Lengkap'), findsNothing);
  });

  testWidgets(
    'Setelan opens Edit Profil as a dedicated page and saves cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: SetelanPage()));
      await tester.pumpAndSettle();

      expect(find.text('Profil & Pengaturan'), findsOneWidget);
      expect(find.text('Liam Richard'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Edit Profil Pasien'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Edit Profil Pasien'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Profil'), findsOneWidget);
      final nameField = find.byType(TextFormField).first;
      await tester.enterText(nameField, 'Tiwi Mustika');
      await tester.scrollUntilVisible(
        find.text('Simpan Perubahan'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.text('Profil & Pengaturan'), findsOneWidget);
      expect(find.text('Tiwi Mustika'), findsOneWidget);
    },
  );

  testWidgets('HomePage switches cleanly across Tiwi tabs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Catatan segera hadir'), findsNothing);
    expect(find.text('Jadwal HD Berikutnya'), findsOneWidget);
    await tester.tap(find.byTooltip('Riwayat HD'));
    await tester.pumpAndSettle();
    expect(find.text('HD #09'), findsOneWidget);

    await tester.tap(find.byTooltip('Pantau HD'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan AI'), findsOneWidget);

    await tester.tap(find.byTooltip('Beranda'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Lihat Analisis Lengkap'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Lihat Analisis Lengkap'));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan AI'), findsOneWidget);

    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Profil & Pengaturan'), findsOneWidget);
  });

  testWidgets('Onboarding pages swipe forward and back cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen2()));
    await tester.pumpAndSettle();

    expect(find.text('Perjalanan Terapi Terukur'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);

    // Geser ke halaman berikutnya
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Analisis Kesehatan Cerdas'), findsOneWidget);
    expect(find.text('Mulai'), findsOneWidget);

    // Geser kembali ke halaman pertama
    await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Perjalanan Terapi Terukur'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);
  });
}
