import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/journal_models.dart';

/// C2 · Sheet Filter Riwayat
Future<JournalFilterState?> showFilterRiwayatSheet(
  BuildContext context, {
  required JournalFilterState initialFilter,
  required List<String> classes,
  required List<String> subjects,
}) {
  return showModalBottomSheet<JournalFilterState>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundWhite,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _FilterRiwayatSheet(
      initialFilter: initialFilter,
      classes: classes,
      subjects: subjects,
    ),
  );
}

class _FilterRiwayatSheet extends StatefulWidget {
  final JournalFilterState initialFilter;
  final List<String> classes;
  final List<String> subjects;

  const _FilterRiwayatSheet({
    required this.initialFilter,
    required this.classes,
    required this.subjects,
  });

  @override
  State<_FilterRiwayatSheet> createState() => _FilterRiwayatSheetState();
}

class _FilterRiwayatSheetState extends State<_FilterRiwayatSheet> {
  late String _selectedClass;
  late String _selectedSubject;

  @override
  void initState() {
    super.initState();
    _selectedClass = widget.initialFilter.selectedClass;
    _selectedSubject = widget.initialFilter.selectedSubject;
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderPrimary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Filter Riwayat',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'KELAS',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.classes.map((cls) {
              final selected = _selectedClass == cls;
              return _FilterChipPill(
                label: cls,
                selected: selected,
                onTap: () => setState(() => _selectedClass = cls),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text(
            'MATA PELAJARAN',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.subjects.map((sub) {
              final selected = _selectedSubject == sub;
              return _FilterChipPill(
                label: sub,
                selected: selected,
                onTap: () => setState(() => _selectedSubject = sub),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pop(const JournalFilterState());
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(
                        color: AppColors.brandPrimary,
                        width: 1.2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop(
                        JournalFilterState(
                          selectedClass: _selectedClass,
                          selectedSubject: _selectedSubject,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandPrimary,
                      foregroundColor: AppColors.textWhite,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Terapkan',
                      style: TextStyle(
                        fontSize: 14.5,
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

class _FilterChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.brandPrimary : AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.brandPrimary : AppColors.borderPrimary,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.textWhite : AppColors.textPrimary,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class ExportSelectionResult {
  final ExportPeriodOption option;
  final DateTime? startDate;
  final DateTime? endDate;

  const ExportSelectionResult({
    required this.option,
    this.startDate,
    this.endDate,
  });
}

/// C3 · Sheet Export Rekap + C4 · Pilih Rentang (termasuk validasi rentang tidak valid)
Future<ExportSelectionResult?> showExportRekapSheet(
  BuildContext context, {
  bool startInRangePicker = false,
  DateTime? initialStartDate,
  DateTime? initialEndDate,
}) {
  return showModalBottomSheet<ExportSelectionResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.backgroundWhite,
    barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) => _ExportRekapSheet(
      startInRangePicker: startInRangePicker,
      initialStartDate: initialStartDate,
      initialEndDate: initialEndDate,
    ),
  );
}

class _ExportRekapSheet extends StatefulWidget {
  final bool startInRangePicker;
  final DateTime? initialStartDate;
  final DateTime? initialEndDate;

  const _ExportRekapSheet({
    required this.startInRangePicker,
    this.initialStartDate,
    this.initialEndDate,
  });

  @override
  State<_ExportRekapSheet> createState() => _ExportRekapSheetState();
}

class _ExportRekapSheetState extends State<_ExportRekapSheet> {
  ExportPeriodOption _selected = ExportPeriodOption.bulanIni;
  late bool _inRangeStep;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _inRangeStep = widget.startInRangePicker;
    _startDate = widget.initialStartDate ?? DateTime(2026, 11, 1);
    _endDate = widget.initialEndDate ?? DateTime(2026, 11, 30);
    if (_inRangeStep) {
      _selected = ExportPeriodOption.pilihRentang;
    }
  }

  bool get _isRangeInvalid => _startDate.isAfter(_endDate);

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2028, 12, 31),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, bottomInset + 20),
      child: _inRangeStep ? _buildRangeStep() : _buildOptionStep(),
    );
  }

  Widget _buildOptionStep() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderPrimary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'Export Rekap',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        _RadioOptionTile(
          label: 'Bulan ini',
          selected: _selected == ExportPeriodOption.bulanIni,
          onTap: () => setState(() => _selected = ExportPeriodOption.bulanIni),
        ),
        const SizedBox(height: 10),
        _RadioOptionTile(
          label: 'Semester ini',
          selected: _selected == ExportPeriodOption.semesterIni,
          onTap: () =>
              setState(() => _selected = ExportPeriodOption.semesterIni),
        ),
        const SizedBox(height: 10),
        _RadioOptionTile(
          label: 'Pilih rentang',
          selected: _selected == ExportPeriodOption.pilihRentang,
          onTap: () => setState(() {
            _selected = ExportPeriodOption.pilihRentang;
            _inRangeStep = true;
          }),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: () {
              if (_selected == ExportPeriodOption.pilihRentang) {
                setState(() => _inRangeStep = true);
                return;
              }
              Navigator.of(context).pop(
                ExportSelectionResult(option: _selected),
              );
            },
            icon: const Icon(Icons.download_rounded, size: 19),
            label: const Text(
              'Unduh Excel',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: AppColors.textWhite,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRangeStep() {
    final invalid = _isRangeInvalid;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderPrimary,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Pilih Rentang',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _inRangeStep = false),
              child: const Text(
                'Opsi lain',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DateRangeBox(
                label: 'Dari',
                value: IndonesianDateFormatter.shortDayMonthYear(_startDate),
                hasError: invalid,
                onTap: () => _pickDate(isStart: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DateRangeBox(
                label: 'Sampai',
                value: IndonesianDateFormatter.shortDayMonthYear(_endDate),
                hasError: invalid,
                onTap: () => _pickDate(isStart: false),
              ),
            ),
          ],
        ),
        if (invalid) ...[
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: AppColors.statusError,
              ),
              SizedBox(width: 8),
              Text(
                'Rentang tanggal tidak valid',
                style: TextStyle(
                  color: AppColors.statusError,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton.icon(
            onPressed: invalid
                ? null
                : () {
                    Navigator.of(context).pop(
                      ExportSelectionResult(
                        option: ExportPeriodOption.pilihRentang,
                        startDate: _startDate,
                        endDate: _endDate,
                      ),
                    );
                  },
            icon: const Icon(Icons.download_rounded, size: 19),
            label: const Text(
              'Unduh Excel',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandPrimary,
              foregroundColor: AppColors.textWhite,
              disabledBackgroundColor: AppColors.disabledButtonBg,
              disabledForegroundColor: AppColors.textSecondary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RadioOptionTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.brandPrimary : AppColors.borderLight,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? AppColors.brandPrimary
                      : AppColors.borderPrimary,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColors.brandPrimary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRangeBox extends StatelessWidget {
  final String label;
  final String value;
  final bool hasError;
  final VoidCallback onTap;

  const _DateRangeBox({
    required this.label,
    required this.value,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasError ? AppColors.statusError : AppColors.borderPrimary,
            width: hasError ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
