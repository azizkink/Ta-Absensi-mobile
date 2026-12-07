import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_badges.dart';
import '../widgets/epic7_empty_states.dart';
import '../widgets/epic7_header.dart';

/// B1 · Jadwal Guru + aksi jurnal & B1b · Jadwal hari lalu (terkunci)
class JadwalMengajarPage extends StatelessWidget {
  final JournalController controller;
  final ValueChanged<JournalScheduleItem> onOpenJournal;

  const JadwalMengajarPage({
    super.key,
    required this.controller,
    required this.onOpenJournal,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.schedulesForSelectedDate;
        final isToday = controller.isSelectedDateToday;
        final subtitle = isToday
            ? '${items.length} jadwal hari ini'
            : '${items.length} jadwal';

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Epic7Header(
                title: 'Jadwal Mengajar Saya',
                subtitle: subtitle,
                roleLabel: 'Guru Mapel',
                bottomPadding: 56,
              ),
              Transform.translate(
                offset: const Offset(0, -32),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      _DateSelectorCard(
                        date: controller.selectedScheduleDate,
                        isToday: isToday,
                        onPrevious: controller.previousScheduleDate,
                        onNext: controller.nextScheduleDate,
                      ),
                      const SizedBox(height: 16),
                      if (items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 24),
                          child: Epic7StateIllustration(
                            icon: Icons.calendar_today_outlined,
                            iconColor: AppColors.brandPrimary,
                            innerBgColor: AppColors.backgroundWhite,
                            title: 'Tidak ada jadwal',
                            subtitle:
                                'Belum ada jadwal mengajar pada tanggal ini. Gunakan panah kiri/kanan untuk berpindah tanggal.',
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            return _ScheduleTimelineRow(
                              item: items[index],
                              onTapAction: () => onOpenJournal(items[index]),
                            );
                          },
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

class _DateSelectorCard extends StatelessWidget {
  final DateTime date;
  final bool isToday;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _DateSelectorCard({
    required this.date,
    required this.isToday,
    required this.onPrevious,
    required this.onNext,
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
      child: Row(
        children: [
          _SquareNavButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Hari sebelumnya',
            onTap: onPrevious,
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  IndonesianDateFormatter.fullDate(date),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (isToday) ...[
                  const SizedBox(height: 4),
                  Epic7Badge.hariIni(),
                ],
              ],
            ),
          ),
          _SquareNavButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Hari berikutnya',
            onTap: onNext,
          ),
        ],
      ),
    );
  }
}

class _SquareNavButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _SquareNavButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.backgroundSoft,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              color: AppColors.brandPrimary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _ScheduleTimelineRow extends StatelessWidget {
  final JournalScheduleItem item;
  final VoidCallback onTapAction;

  const _ScheduleTimelineRow({
    required this.item,
    required this.onTapAction,
  });

  @override
  Widget build(BuildContext context) {
    final isKegiatan = item.type == ScheduleType.kegiatan;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left Time Column
        SizedBox(
          width: 48,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item.startTime,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                Text(
                  item.endTime,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        // Right Schedule Card
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isKegiatan
                  ? AppColors.kegiatanCardBg
                  : AppColors.backgroundWhite,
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
                    Epic7Badge.scheduleType(item.type),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.home_outlined,
                      size: 15,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      item.className,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildFooterRow(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFooterRow() {
    // Locked past day (B1b)
    if (item.isLocked) {
      return Row(
        children: [
          if (item.status == JournalStatus.terisi)
            Epic7Badge.terisi()
          else
            Flexible(
              child: Epic7Badge.tidakMengisi(),
            ),
          const SizedBox(width: 8),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: onTapAction,
            icon: const Icon(Icons.lock_outline_rounded, size: 15),
            label: const Text('Lihat Jurnal'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              backgroundColor: AppColors.backgroundWhite,
              side: const BorderSide(color: AppColors.borderPrimary, width: 1),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    // Today — Terisi or Draft (B1)
    if (item.status == JournalStatus.terisi ||
        item.status == JournalStatus.draft) {
      return Row(
        children: [
          if (item.status == JournalStatus.terisi)
            Epic7Badge.terisi()
          else
            Epic7Badge.draft(),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: onTapAction,
            icon: const Icon(Icons.edit_outlined, size: 15),
            label: const Text('Ubah Jurnal'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              backgroundColor: AppColors.backgroundWhite,
              side: const BorderSide(color: AppColors.borderPrimary, width: 1),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );
    }

    // Today — Belum Diisi (B1)
    return Align(
      alignment: Alignment.centerRight,
      child: ElevatedButton.icon(
        onPressed: onTapAction,
        icon: const Icon(Icons.edit_outlined, size: 15),
        label: const Text('Isi Jurnal'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandPrimary,
          foregroundColor: AppColors.textWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          minimumSize: const Size(0, 38),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
