import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/jurnal/pages/journal_shell_page.dart';

void main() {
  runApp(const AbsensiJurnalApp());
}

class AbsensiJurnalApp extends StatelessWidget {
  const AbsensiJurnalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HADIRA - Jurnal Mengajar Guru',
      theme: AppTheme.lightTheme,
      home: const JournalShellPage(),
    );
  }
}
