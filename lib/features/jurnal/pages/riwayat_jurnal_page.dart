import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_badges.dart';
import '../widgets/epic7_dialogs.dart';
import '../widgets/epic7_empty_states.dart';
import '../widgets/epic7_header.dart';
import '../widgets/epic7_sheets.dart';
import '../widgets/epic7_toast.dart';

/// C1–C10 · Riwayat Jurnal Saya (default, filter, export rekap, rentang invalid,
/// toast export, dialog no data, unduh per entry, kosong, gagal memuat, loading)
class RiwayatJurnalPage extends StatelessWidget {
  final JournalController controller;
  final ValueChanged<JournalScheduleItem> onOpenJournal;

  const RiwayatJurnalPage({
    super.key,
    required this.controller,
    required this.onOpenJournal,
  });

  Future<void> _openFilter(BuildContext context) async {
    final result = await showFilterRiwayatSheet(
      context,
      initialFilter: controller.filter,
      classes: controller.availableClasses,
      subjects: controller.availableSubjects,
    );
    if (result != null) {
      controller.applyFilter(result);
    }
  }

  Future<void> _openExport(
    BuildContext context, {
    bool startInRangePicker = false,
  }) async {
    final result = await showExportRekapSheet(
      context,
      startInRangePicker: startInRangePicker,
    );
    if (result == null || !context.mounted) return;

    // Check if data exists for the selected range/period (C6 vs C5)
    bool hasData = controller.filteredHistory.isNotEmpty;
    if (result.option == ExportPeriodOption.pilihRentang &&
        result.startDate != null &&
        result.endDate != null) {
      hasData = controller.hasDataInRange(result.startDate!, result.endDate!);
    }

    if (!hasData) {
      await Epic7Dialogs.showNoExportData(context);
      return;
    }

    Epic7Toast.show(
      context,
      message:
          'Sedang memproses export, Anda akan menerima notifikasi begitu selesai',
      type: Epic7ToastType.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final monthLabel =
            IndonesianDateFormatter.monthYear(controller.selectedHistoryMonth);
        final items = controller.filteredHistory;
        final viewMode = controller.historyViewMode;
        final totalCount = controller.historyMonthTotalCount;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Epic7Header(
                title: 'Riwayat Jurnal Saya',
                subtitle: '$monthLabel · $totalCount jadwal',
                roleLabel: 'Guru Mapel',
                bottomPadding: 56,
              ),
              Transform.translate(
                offset: const Offset(0, -32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _MonthAndActionsCard(
                        monthLabel: monthLabel,
                        isFilterActive: controller.filter.isActive,
                        onPreviousMonth: controller.previousHistoryMonth,
                        onNextMonth: controller.nextHistoryMonth,
                        onFilter: () => _openFilter(context),
                        onExport: () => _openExport(context),
                      ),
                      const SizedBox(height: 16),
                      _buildBody(context, viewMode, items),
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

  Widget _buildBody(
    BuildContext context,
    HistoryViewMode viewMode,
    List<JournalScheduleItem> items,
  ) {
    // C10 · Loading Skeleton
    if (viewMode == HistoryViewMode.loading) {
      return Column(
        children: List.generate(
          5,
          (_) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                const SizedBox(width: 56),
                Expanded(
                  child: Container(
                    height: 108,
                    decoration: BoxDecoration(
                      color: AppColors.skeletonBg,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.borderLight, width: 1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // C9 · Gagal memuat
    if (viewMode == HistoryViewMode.error) {
      return Padding(
        padding: const EdgeInsets.only(top: 28),
        child: Epic7StateIllustration(
          icon: Icons.wifi_rounded,
          iconColor: AppColors.statusError,
          innerBgColor: AppColors.statusBgError,
          title: 'Gagal memuat riwayat',
          subtitle: 'Gagal memuat riwayat. Coba lagi.',
          actionLabel: 'Coba Lagi',
          onAction: () => controller.setHistoryViewMode(HistoryViewMode.normal),
        ),
      );
    }

    // C8 · Kosong
    if (viewMode == HistoryViewMode.empty || items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 28),
        child: Epic7StateIllustration(
          icon: Icons.description_outlined,
          iconColor: AppColors.brandPrimary,
          innerBgColor: AppColors.backgroundWhite,
          title: 'Belum ada data jurnal',
          subtitle: 'Belum ada data jurnal pada rentang tanggal ini',
        ),
      );
    }

    // C1 · Riwayat default
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        final item = items[index];
        return _HistoryEntryRow(
          item: item,
          onTap: () => onOpenJournal(item),
          onDownload: () {
            // C7 · Unduh per entry toast
            Epic7Toast.show(
              context,
              message: 'Jurnal berhasil diunduh',
              type: Epic7ToastType.success,
            );
          },
        );
      },
    );
  }
}

class _MonthAndActionsCard extends StatelessWidget {
  final String monthLabel;
  final bool isFilterActive;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onFilter;
  final VoidCallback onExport;

  const _MonthAndActionsCard({
    required this.monthLabel,
    required this.isFilterActive,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onFilter,
    required this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              _MonthNavButton(
                icon: Icons.chevron_left_rounded,
                onTap: onPreviousMonth,
              ),
              Expanded(
                child: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _MonthNavButton(
                icon: Icons.chevron_right_rounded,
                onTap: onNextMonth,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: onFilter,
                    icon: const Icon(Icons.filter_alt_outlined, size: 17),
                    label: Text(isFilterActive ? 'Filter •' : 'Filter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      backgroundColor: isFilterActive
                          ? AppColors.backgroundSoft
                          : AppColors.backgroundWhite,
                      side: BorderSide(
                        color: isFilterActive
                            ? AppColors.brandPrimary
                            : AppColors.borderPrimary,
                        width: 1,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: onExport,
                    icon: const Icon(Icons.download_rounded, size: 17),
                    label: const Text('Export Rekap'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      backgroundColor: AppColors.backgroundWhite,
                      side: const BorderSide(
                        color: AppColors.brandPrimary,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MonthNavButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.backgroundSoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: AppColors.brandPrimary, size: 20),
        ),
      ),
    );
  }
}

class _HistoryEntryRow extends StatelessWidget {
  final JournalScheduleItem item;
  final VoidCallback onTap;
  final VoidCallback onDownload;

  const _HistoryEntryRow({
    required this.item,
    required this.onTap,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final isKegiatan = item.type == ScheduleType.kegiatan;
    final isMissed = item.status == JournalStatus.tidakMengisi;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date column
        SizedBox(
          width: 52,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  IndonesianDateFormatter.dayMonthShort(item.date),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                Text(
                  IndonesianDateFormatter.shortWeekday(item.date),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Card
        Expanded(
          child: Material(
            color: isKegiatan
                ? AppColors.kegiatanCardBg
                : AppColors.backgroundWhite,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.borderLight, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (item.status == JournalStatus.terisi)
                          Epic7Badge.terisi()
                        else if (item.status == JournalStatus.draft)
                          Epic7Badge.draft()
                        else
                          Epic7Badge.tidakMengisi(),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.home_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            '${item.className} · ${item.timeRange}',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12.5,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            isMissed
                                ? 'Guru Mapel tidak mengisi jurnal'
                                : (item.materi.isEmpty
                                    ? 'Belum ada catatan materi'
                                    : item.materi),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isMissed
                                  ? AppColors.textSecondary
                                  : AppColors.textPrimary,
                              fontSize: 13,
                              fontStyle: isMissed
                                  ? FontStyle.italic
                                  : FontStyle.normal,
                            ),
                          ),
                        ),
                        if (item.isLocked) ...[
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.lock_outline_rounded,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                        ],
                        if (!isMissed) ...[
                          const SizedBox(width: 8),
                          Material(
                            color: AppColors.backgroundWhite,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: onDownload,
                              customBorder: const CircleBorder(),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.download_rounded,
                                  size: 17,
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
