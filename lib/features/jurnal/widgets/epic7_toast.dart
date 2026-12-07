import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';

enum Epic7ToastType {
  success,
  warning,
  info,
}

class Epic7Toast {
  Epic7Toast._();

  static OverlayEntry? _activeEntry;
  static Timer? _timer;

  static void show(
    BuildContext context, {
    required String message,
    required Epic7ToastType type,
    Duration duration = const Duration(seconds: 3),
  }) {
    dismiss();

    final overlay = Overlay.of(context, rootOverlay: true);
    late final Color bgColor;
    late final IconData icon;

    switch (type) {
      case Epic7ToastType.success:
        bgColor = AppColors.statusSuccess;
        icon = Icons.check_rounded;
        break;
      case Epic7ToastType.warning:
        bgColor = AppColors.statusWarningToast;
        icon = Icons.cloud_off_outlined;
        break;
      case Epic7ToastType.info:
        bgColor = AppColors.statusInfo;
        icon = Icons.schedule_rounded;
        break;
    }

    _activeEntry = OverlayEntry(
      builder: (ctx) {
        final topInset = MediaQuery.of(ctx).padding.top;
        return Positioned(
          top: topInset + 12,
          left: 16,
          right: 16,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onTap: dismiss,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.brandPrimary.withValues(alpha: 0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(icon, color: AppColors.textWhite, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(
                          color: AppColors.textWhite,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(_activeEntry!);
    _timer = Timer(duration, dismiss);
  }

  static void dismiss() {
    _timer?.cancel();
    _timer = null;
    _activeEntry?.remove();
    _activeEntry = null;
  }
}
