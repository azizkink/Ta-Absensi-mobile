import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';

class Epic7Header extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String roleLabel;
  final bool showBackButton;
  final VoidCallback? onBack;
  final double bottomPadding;

  const Epic7Header({
    super.key,
    required this.title,
    this.subtitle,
    this.roleLabel = 'Guru Mapel',
    this.showBackButton = false,
    this.onBack,
    this.bottomPadding = 56,
  });

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
        child: Stack(
          children: [
            // Top-right large decorative circle
            Positioned(
              right: -36,
              top: -40 + topInset * 0.3,
              child: Container(
                width: 176,
                height: 176,
                decoration: BoxDecoration(
                  color: AppColors.headerCircle.withValues(alpha: 0.7),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Lower-right smaller decorative circle
            Positioned(
              right: 52,
              bottom: -24,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.headerCircle.withValues(alpha: 0.5),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Main header content
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                topInset + 20,
                20,
                bottomPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showBackButton) ...[
                        Material(
                          color: AppColors.brandSecondary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onBack ?? () => Navigator.of(context).maybePop(),
                            child: const SizedBox(
                              width: 36,
                              height: 36,
                              child: Icon(
                                Icons.chevron_left_rounded,
                                color: AppColors.textWhite,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.brandSecondary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          roleLabel,
                          style: const TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            height: 1.33,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textWhite,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.25,
                      height: 1.33,
                    ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        color: AppColors.headerSubtitle,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                        height: 1.38,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
