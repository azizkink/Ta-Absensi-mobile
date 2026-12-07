import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';

class Epic7Dialogs {
  Epic7Dialogs._();

  /// D1 · Keluar tanpa menyimpan
  /// Returns `true` if user chooses "Keluar & Buang", `false` for "Lanjut Mengisi"
  static Future<bool> showUnsavedChanges(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
      builder: (_) => _Epic7CenterDialog(
        icon: Icons.warning_amber_rounded,
        iconBg: AppColors.statusBgWarning,
        iconColor: AppColors.statusWarning,
        title: 'Perubahan belum disimpan',
        description:
            'Jurnal yang sudah Anda ketik belum disimpan.\nKeluar dan buang isian ini?',
        primaryLabel: 'Lanjut Mengisi',
        onPrimary: () => Navigator.of(context).pop(false),
        secondaryLabel: 'Keluar & Buang',
        secondaryTextColor: AppColors.statusError,
        secondaryBorderColor: AppColors.statusError,
        onSecondary: () => Navigator.of(context).pop(true),
      ),
    );
    return result ?? false;
  }

  /// D2 · Draft gagal terkirim
  /// Returns `true` if user chooses "Coba Kirim Ulang", `false` for "Nanti"
  static Future<bool> showDraftFailed(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
      builder: (_) => _Epic7CenterDialog(
        icon: Icons.cloud_off_outlined,
        iconBg: AppColors.statusBgWarning,
        iconColor: AppColors.statusWarning,
        title: 'Draft belum terkirim',
        description:
            'Jurnal tersimpan di perangkat, tetapi belum dapat dikirim. Periksa koneksi lalu coba kirim ulang.',
        primaryLabel: 'Coba Kirim Ulang',
        onPrimary: () => Navigator.of(context).pop(true),
        secondaryLabel: 'Nanti',
        secondaryTextColor: AppColors.textPrimary,
        secondaryBorderColor: AppColors.brandPrimary,
        onSecondary: () => Navigator.of(context).pop(false),
      ),
    );
    return result ?? false;
  }

  /// D3 · Konfirmasi simpan perubahan
  /// Returns `true` if user confirms "Simpan Perubahan"
  static Future<bool> showConfirmSaveChanges(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
      builder: (_) => _Epic7CenterDialog(
        icon: Icons.check_rounded,
        iconBg: AppColors.statusBgSuccess,
        iconColor: AppColors.statusSuccess,
        title: 'Simpan perubahan jurnal?',
        description:
            'Jurnal hanya dapat diubah pada hari yang sama.\nSetelah hari berganti, jurnal akan terkunci.',
        primaryLabel: 'Simpan Perubahan',
        onPrimary: () => Navigator.of(context).pop(true),
        secondaryLabel: 'Batal',
        secondaryTextColor: AppColors.textPrimary,
        secondaryBorderColor: AppColors.brandPrimary,
        onSecondary: () => Navigator.of(context).pop(false),
      ),
    );
    return result ?? false;
  }

  /// C6 · Dialog tidak ada data
  static Future<void> showNoExportData(BuildContext context) async {
    await showDialog<void>(
      context: context,
      barrierColor: AppColors.brandPrimary.withValues(alpha: 0.45),
      builder: (_) => _Epic7CenterDialog(
        icon: Icons.description_outlined,
        iconBg: AppColors.statusBgWarning,
        iconColor: AppColors.statusWarning,
        title: 'Tidak ada data',
        description: 'Tidak ada data pada rentang ini untuk diekspor',
        primaryLabel: 'Mengerti',
        onPrimary: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _Epic7CenterDialog extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String description;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final Color? secondaryTextColor;
  final Color? secondaryBorderColor;
  final VoidCallback? onSecondary;

  const _Epic7CenterDialog({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.secondaryTextColor,
    this.secondaryBorderColor,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      backgroundColor: AppColors.backgroundWhite,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPrimary,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandPrimary,
                  foregroundColor: AppColors.textWhite,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  primaryLabel,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: onSecondary,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: secondaryTextColor ?? AppColors.textPrimary,
                    side: BorderSide(
                      color: secondaryBorderColor ?? AppColors.brandPrimary,
                      width: 1.2,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    secondaryLabel!,
                    style: const TextStyle(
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
    );
  }
}
