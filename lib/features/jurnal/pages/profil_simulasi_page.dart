import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_dialogs.dart';
import '../widgets/epic7_header.dart';
import '../widgets/epic7_sheets.dart';
import '../widgets/epic7_toast.dart';
import 'isi_jurnal_page.dart';

/// Tab Profil + Panel Simulasi Skenario Epic 7 agar seluruh 32 layar/state di Figma
/// bisa diuji langsung dengan 1 ketukan selain alur normal.
class ProfilSimulasiPage extends StatelessWidget {
  final JournalController controller;
  final ValueChanged<JournalScheduleItem> onOpenJournal;

  const ProfilSimulasiPage({
    super.key,
    required this.controller,
    required this.onOpenJournal,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Epic7Header(
                title: 'Profil Guru',
                subtitle: 'NIP 19890412 201503 1 004 · Matematika',
                roleLabel: 'Guru Mapel',
                bottomPadding: 56,
              ),
              Transform.translate(
                offset: const Offset(0, -32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Teacher Info Card
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color:
                                  AppColors.brandPrimary.withValues(alpha: 0.06),
                              blurRadius: 14,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: const BoxDecoration(
                                color: AppColors.brandPrimary,
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Text(
                                  'AR',
                                  style: TextStyle(
                                    color: AppColors.textWhite,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ahmad Rizky, S.Pd.',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Guru Mata Pelajaran · Matematika',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Offline Simulation Switch (A10 / A11 / D2)
                      Material(
                        color: AppColors.backgroundWhite,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: const BorderSide(color: AppColors.borderLight),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 6,
                          ),
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: controller.simulateOffline,
                            activeThumbColor: AppColors.brandPrimary,
                            title: const Text(
                              'Simulasi Koneksi Putus (Draft A10/A11)',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: const Text(
                              'Aktifkan untuk menyimpan jurnal sebagai draft offline.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                            onChanged: controller.setSimulateOffline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Quick Scenario Launcher for every Epic 7 Figma screen
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pratinjau State & Edge Case Epic 7',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Ketuk untuk menguji langsung setiap skenario layar dari desain Figma Epic 7.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12.5,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _ScenarioChip(
                                  label: 'A3 · Error Validasi',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => IsiJurnalPage(
                                        controller: controller,
                                        schedule: JournalScheduleItem(
                                          id: 'demo_a3',
                                          title: 'Matematika Wajib',
                                          type: ScheduleType.pelajaran,
                                          className: 'XI IPA 2',
                                          date: controller.today,
                                          startTime: '07:00',
                                          endTime: '08:30',
                                          status: JournalStatus.belumDiisi,
                                        ),
                                        initialShowValidationError: true,
                                        autoFocusMateri: false,
                                      ),
                                    ),
                                  ),
                                ),
                                _ScenarioChip(
                                  label: 'A7 · Terkunci (Lewat Hari)',
                                  onTap: () {
                                    final locked =
                                        controller.findScheduleById('sch_27_1');
                                    if (locked != null) onOpenJournal(locked);
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'A8 · Jadwal Kegiatan',
                                  onTap: () {
                                    final kegiatan = controller
                                        .findScheduleById('sch_today_1');
                                    if (kegiatan != null) {
                                      onOpenJournal(kegiatan);
                                    }
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'A9 · Guru Tidak Hadir',
                                  onTap: () => onOpenJournal(
                                    JournalScheduleItem(
                                      id: 'demo_a9',
                                      title: 'Matematika Wajib',
                                      type: ScheduleType.pelajaran,
                                      className: 'XI IPA 2',
                                      date: controller.today,
                                      startTime: '07:00',
                                      endTime: '08:30',
                                      status: JournalStatus.belumDiisi,
                                      isTeacherAbsent: true,
                                    ),
                                  ),
                                ),
                                _ScenarioChip(
                                  label: 'A12 · Guru Pengganti Ditolak',
                                  onTap: () => onOpenJournal(
                                    JournalScheduleItem(
                                      id: 'demo_a12',
                                      title: 'Matematika Wajib',
                                      type: ScheduleType.pelajaran,
                                      className: 'XI IPA 2',
                                      date: controller.today,
                                      startTime: '07:00',
                                      endTime: '08:30',
                                      status: JournalStatus.belumDiisi,
                                      accessBlock:
                                          JournalAccessBlock.substituteRejected,
                                    ),
                                  ),
                                ),
                                _ScenarioChip(
                                  label: 'A13 · Jadwal Tidak Ditemukan',
                                  onTap: () => onOpenJournal(
                                    JournalScheduleItem(
                                      id: 'demo_a13',
                                      title: 'Matematika Wajib',
                                      type: ScheduleType.pelajaran,
                                      className: 'XI IPA 2',
                                      date: controller.today,
                                      startTime: '07:00',
                                      endTime: '08:30',
                                      status: JournalStatus.belumDiisi,
                                      accessBlock:
                                          JournalAccessBlock.scheduleNotFound,
                                    ),
                                  ),
                                ),
                                _ScenarioChip(
                                  label: 'A14 · Tidak Punya Akses',
                                  onTap: () => onOpenJournal(
                                    JournalScheduleItem(
                                      id: 'demo_a14',
                                      title: 'Matematika Wajib',
                                      type: ScheduleType.pelajaran,
                                      className: 'XI IPA 2',
                                      date: controller.today,
                                      startTime: '07:00',
                                      endTime: '08:30',
                                      status: JournalStatus.belumDiisi,
                                      accessBlock: JournalAccessBlock.noAccess,
                                    ),
                                  ),
                                ),
                                _ScenarioChip(
                                  label: 'Detail · Dikoreksi Admin',
                                  onTap: () {
                                    final adminItem = controller
                                        .findScheduleById('sch_28_admin');
                                    if (adminItem != null) {
                                      onOpenJournal(adminItem);
                                    }
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'C4 · Rentang Tidak Valid',
                                  onTap: () async {
                                    await showExportRekapSheet(
                                      context,
                                      startInRangePicker: true,
                                      initialStartDate: DateTime(2026, 11, 30),
                                      initialEndDate: DateTime(2026, 11, 1),
                                    );
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'C6 · Dialog Tidak Ada Data',
                                  onTap: () =>
                                      Epic7Dialogs.showNoExportData(context),
                                ),
                                _ScenarioChip(
                                  label: 'C8 · Riwayat Kosong',
                                  onTap: () {
                                    controller.setHistoryViewMode(
                                        HistoryViewMode.empty);
                                    controller.setActiveTab(0);
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'C9 · Gagal Memuat',
                                  onTap: () {
                                    controller.setHistoryViewMode(
                                        HistoryViewMode.error);
                                    controller.setActiveTab(0);
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'C10 · Loading Skeleton',
                                  onTap: () {
                                    controller.setHistoryViewMode(
                                        HistoryViewMode.loading);
                                    controller.setActiveTab(0);
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'D1 · Keluar Tanpa Simpan',
                                  onTap: () =>
                                      Epic7Dialogs.showUnsavedChanges(context),
                                ),
                                _ScenarioChip(
                                  label: 'D2 · Draft Gagal Terkirim',
                                  onTap: () async {
                                    final resend =
                                        await Epic7Dialogs.showDraftFailed(
                                      context,
                                    );
                                    if (resend && context.mounted) {
                                      Epic7Toast.show(
                                        context,
                                        message: 'Draft jurnal berhasil dikirim',
                                        type: Epic7ToastType.success,
                                      );
                                    }
                                  },
                                ),
                                _ScenarioChip(
                                  label: 'D3 · Konfirmasi Ubah',
                                  onTap: () =>
                                      Epic7Dialogs.showConfirmSaveChanges(
                                          context),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScenarioChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ScenarioChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSoft,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
