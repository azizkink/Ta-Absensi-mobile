import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../models/journal_models.dart';

class Epic7Badge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final double horizontalPadding;
  final double verticalPadding;

  const Epic7Badge({
    super.key,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
    this.icon,
    this.horizontalPadding = 10,
    this.verticalPadding = 4,
  });

  factory Epic7Badge.scheduleType(ScheduleType type) {
    if (type == ScheduleType.kegiatan) {
      return const Epic7Badge(
        label: 'Kegiatan',
        backgroundColor: AppColors.backgroundWhite,
        textColor: AppColors.statusWarning,
        verticalPadding: 3,
      );
    }
    return const Epic7Badge(
      label: 'Pelajaran',
      backgroundColor: AppColors.statusBgInfo,
      textColor: AppColors.statusInfo,
      verticalPadding: 3,
    );
  }

  factory Epic7Badge.terisi({String label = 'Terisi'}) {
    return Epic7Badge(
      label: label,
      backgroundColor: AppColors.statusBgSuccess,
      textColor: AppColors.statusSuccess,
      icon: Icons.check_rounded,
    );
  }

  factory Epic7Badge.belumDiisi() {
    return const Epic7Badge(
      label: 'Belum Diisi',
      backgroundColor: AppColors.statusBgInfo,
      textColor: AppColors.statusInfo,
      icon: Icons.edit_outlined,
    );
  }

  factory Epic7Badge.tidakMengisi({bool useLockIcon = false}) {
    return Epic7Badge(
      label: 'Tidak Mengisi Jurnal',
      backgroundColor: AppColors.statusBgNeutral,
      textColor: AppColors.statusNeutralText,
      icon: useLockIcon ? Icons.lock_outline_rounded : Icons.remove_circle_outline_rounded,
    );
  }

  factory Epic7Badge.draft() {
    return const Epic7Badge(
      label: 'Draft',
      backgroundColor: AppColors.statusBgWarning,
      textColor: AppColors.statusWarning,
      icon: Icons.cloud_off_outlined,
    );
  }

  factory Epic7Badge.terkirim() {
    return const Epic7Badge(
      label: 'Terkirim',
      backgroundColor: AppColors.statusBgSuccess,
      textColor: AppColors.statusSuccess,
      icon: Icons.check_rounded,
    );
  }

  factory Epic7Badge.hariIni() {
    return const Epic7Badge(
      label: 'Hari Ini',
      backgroundColor: AppColors.statusBgSuccess,
      textColor: AppColors.statusSuccess,
      verticalPadding: 2,
    );
  }

  factory Epic7Badge.filledTime(String time) {
    return Epic7Badge(
      label: 'Diisi $time',
      backgroundColor: AppColors.statusBgInfo,
      textColor: AppColors.statusInfo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
