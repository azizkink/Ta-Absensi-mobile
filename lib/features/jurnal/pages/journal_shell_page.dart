import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_bottom_nav.dart';
import 'isi_jurnal_page.dart';
import 'jadwal_mengajar_page.dart';
import 'jadwal_status_overview_page.dart';
import 'notifikasi_jurnal_page.dart';
import 'profil_simulasi_page.dart';
import 'riwayat_jurnal_page.dart';

class JournalShellPage extends StatefulWidget {
  final JournalController? controller;

  const JournalShellPage({super.key, this.controller});

  @override
  State<JournalShellPage> createState() => _JournalShellPageState();
}

class _JournalShellPageState extends State<JournalShellPage> {
  late final JournalController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? JournalController();
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openJournal(JournalScheduleItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => IsiJurnalPage(
          controller: _controller,
          schedule: item,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final activeIndex = _controller.activeTabIndex;

        return Scaffold(
          backgroundColor: AppColors.backgroundPrimary,
          body: IndexedStack(
            index: activeIndex,
            children: [
              // 0 · Beranda -> C1–C10 Riwayat Jurnal Saya (active Beranda tab in Figma C1)
              RiwayatJurnalPage(
                controller: _controller,
                onOpenJournal: _openJournal,
              ),
              // 1 · Kelas Saya -> 2969:39604 Ringkasan 3 Status Jurnal
              JadwalStatusOverviewPage(
                controller: _controller,
                onOpenJournal: _openJournal,
              ),
              // 2 · Jadwal -> B1 & B1b Jadwal Mengajar Saya
              JadwalMengajarPage(
                controller: _controller,
                onOpenJournal: _openJournal,
              ),
              // 3 · Notifikasi -> B2 Notifikasi Pengingat Jurnal
              NotifikasiJurnalPage(
                controller: _controller,
                onOpenJournal: _openJournal,
              ),
              // 4 · Profil -> Profil Guru + Simulasi Skenario Epic 7
              ProfilSimulasiPage(
                controller: _controller,
                onOpenJournal: _openJournal,
              ),
            ],
          ),
          bottomNavigationBar: Epic7BottomNav(
            currentIndex: activeIndex,
            unreadNotificationCount: _controller.unreadNotificationCount,
            onTap: (index) {
              // Reset Riwayat view mode back to normal when manually tapping Beranda tab
              if (index == 0 &&
                  activeIndex != 0 &&
                  _controller.historyViewMode != HistoryViewMode.normal) {
                _controller.setHistoryViewMode(HistoryViewMode.normal);
              }
              _controller.setActiveTab(index);
            },
          ),
        );
      },
    );
  }
}
