import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_badges.dart';
import '../widgets/epic7_header.dart';

/// Frame 2969:39604 · Jadwal Guru · 3 status jurnal (Terisi, Belum Diisi, Tidak Mengisi)
class JadwalStatusOverviewPage extends StatefulWidget {
  final JournalController controller;
  final ValueChanged<JournalScheduleItem> onOpenJournal;

  const JadwalStatusOverviewPage({
    super.key,
    required this.controller,
    required this.onOpenJournal,
  });

  @override
  State<JadwalStatusOverviewPage> createState() =>
      _JadwalStatusOverviewPageState();
}

class _JadwalStatusOverviewPageState extends State<JadwalStatusOverviewPage> {
  JournalStatus? _selectedStatusFilter;

  @override
  Widget build(BuildContext context) {
    final allItems = widget.controller.threeStatusOverviewItems;
    final visibleItems = _selectedStatusFilter == null
        ? allItems
        : allItems.where((e) => e.status == _selectedStatusFilter).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Epic7Header(
            title: 'Jadwal Mengajar',
            subtitle: IndonesianDateFormatter.fullDate(widget.controller.today),
            roleLabel: 'Guru Mata Pelajaran',
            bottomPadding: 56,
          ),
          Transform.translate(
            offset: const Offset(0, -32),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // 3-Status Legend / Filter Pill Bar
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundWhite,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.brandPrimary.withValues(alpha: 0.06),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _SelectableStatusPill(
                          selected: _selectedStatusFilter == JournalStatus.terisi,
                          onTap: () => _toggleFilter(JournalStatus.terisi),
                          child: Epic7Badge.terisi(),
                        ),
                        _SelectableStatusPill(
                          selected:
                              _selectedStatusFilter == JournalStatus.belumDiisi,
                          onTap: () => _toggleFilter(JournalStatus.belumDiisi),
                          child: Epic7Badge.belumDiisi(),
                        ),
                        _SelectableStatusPill(
                          selected: _selectedStatusFilter ==
                              JournalStatus.tidakMengisi,
                          onTap: () =>
                              _toggleFilter(JournalStatus.tidakMengisi),
                          child: Epic7Badge.tidakMengisi(useLockIcon: true),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...visibleItems.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _ThreeStatusCard(
                        item: item,
                        onTap: () => widget.onOpenJournal(item),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleFilter(JournalStatus status) {
    setState(() {
      if (_selectedStatusFilter == status) {
        _selectedStatusFilter = null;
      } else {
        _selectedStatusFilter = status;
      }
    });
  }
}

class _SelectableStatusPill extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  const _SelectableStatusPill({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.brandPrimary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _ThreeStatusCard extends StatelessWidget {
  final JournalScheduleItem item;
  final VoidCallback onTap;

  const _ThreeStatusCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isPast = item.status == JournalStatus.tidakMengisi;
    final metaText = isPast
        ? 'Kemarin · ${item.startTime} · ${item.className}'
        : '${item.startTime} – ${item.endTime} · ${item.className}';

    return Material(
      color: AppColors.backgroundWhite,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderLight, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (item.status == JournalStatus.terisi)
                    Epic7Badge.terisi()
                  else if (item.status == JournalStatus.belumDiisi)
                    Epic7Badge.belumDiisi()
                  else
                    Epic7Badge.tidakMengisi(useLockIcon: true),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_rounded,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    metaText,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              if (item.status == JournalStatus.belumDiisi) ...[
                const SizedBox(height: 12),
                const Text(
                  'Masih bisa diisi hingga 23:59 hari ini',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.textWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Isi Jurnal',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
