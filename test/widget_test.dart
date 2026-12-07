import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:absensi_jurnal_guru/main.dart';

void main() {
  testWidgets('Epic 7 Jadwal -> Isi Jurnal -> Validasi -> Simpan flow',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AbsensiJurnalApp());
    await tester.pumpAndSettle();

    // B1 · Jadwal Mengajar Saya loads by default
    expect(find.text('Jadwal Mengajar Saya'), findsOneWidget);
    expect(find.text('Hari Ini'), findsOneWidget);
    expect(find.text('Upacara Bendera'), findsOneWidget);

    // Open Isi Jurnal on Kegiatan card (A8)
    await tester.tap(find.text('Isi Jurnal').first);
    await tester.pumpAndSettle();
    expect(find.text('Isi Jurnal Mengajar'), findsOneWidget);
    expect(find.text('Kegiatan'), findsOneWidget);

    // Trigger A3 validation error when empty
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Materi dan deskripsi kegiatan wajib diisi'),
      findsOneWidget,
    );

    // Fill Materi and Deskripsi (A2)
    await tester.enterText(
      find.byType(TextField).at(0),
      'Upacara Bendera Hari Senin',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'Pelaksanaan upacara berjalan tertib bersama seluruh siswa.',
    );
    await tester.pump();

    // Save (A4 -> A5)
    await tester.tap(find.text('Simpan'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Menyimpan...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(find.text('Simpan Perubahan'), findsOneWidget);

    // Dismiss any pending toast timer before test ends
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Epic 7 Bottom Nav switches across Riwayat, 3 Status, Notifikasi, Profil',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AbsensiJurnalApp());
    await tester.pumpAndSettle();

    // Switch to Beranda -> Riwayat Jurnal Saya (C1)
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Jurnal Saya'), findsOneWidget);
    expect(find.text('Export Rekap'), findsOneWidget);

    // Open Filter Sheet (C2)
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Riwayat'), findsOneWidget);
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();

    // Switch to Notifikasi (B2)
    await tester.tap(find.text('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('2 belum dibaca'), findsOneWidget);

    // Switch to Kelas Saya -> 3 status jurnal overview
    await tester.tap(find.text('Kelas Saya'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal Mengajar'), findsOneWidget);
    expect(find.text('Masih bisa diisi hingga 23:59 hari ini'), findsOneWidget);

    // Switch to Profil -> Simulasi Skenario Epic 7
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Pratinjau State & Edge Case Epic 7'), findsOneWidget);
  });
}
