import 'package:flutter/material.dart';
import '../../../core/constants/app_color.dart';
import '../data/journal_controller.dart';
import '../models/journal_models.dart';
import '../widgets/epic7_header.dart';
import '../widgets/epic7_toast.dart';

/// B2 · Notifikasi pengingat jurnal
class NotifikasiJurnalPage extends StatelessWidget {
  final JournalController controller;
  final ValueChanged<JournalScheduleItem> onOpenJournal;

  const NotifikasiJurnalPage({
    super.key,
    required this.controller,
    required this.onOpenJournal,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.notifications;
        final unreadCount = controller.unreadNotificationCount;

        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Epic7Header(
                title: 'Notifikasi',
                subtitle: unreadCount > 0
                    ? '$unreadCount belum dibaca'
                    : 'Semua notifikasi telah dibaca',
                roleLabel: 'Guru Mapel',
                bottomPadding: 28,
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final notif = items[index];
                    return _NotificationCard(
                      item: notif,
                      onTapCard: () {
                        controller.markNotificationRead(notif.id);
                        if (!notif.isJournalReminder) {
                          Epic7Toast.show(
                            context,
                            message: notif.subtitle,
                            type: Epic7ToastType.info,
                          );
                        }
                      },
                      onTapFillJournal: notif.isJournalReminder
                          ? () {
                              final target = notif.scheduleId != null
                                  ? controller.findScheduleById(notif.scheduleId!)
                                  : null;
                              if (target != null) {
                                onOpenJournal(target);
                              }
                            }
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final JournalNotificationItem item;
  final VoidCallback onTapCard;
  final VoidCallback? onTapFillJournal;

  const _NotificationCard({
    required this.item,
    required this.onTapCard,
    this.onTapFillJournal,
  });

  @override
  Widget build(BuildContext context) {
    final isReminder = item.isJournalReminder;

    return Material(
      color: AppColors.backgroundWhite,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTapCard,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.borderLight, width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isReminder
                      ? AppColors.statusBgWarning
                      : AppColors.backgroundSoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isReminder
                      ? Icons.edit_outlined
                      : Icons.notifications_none_rounded,
                  size: 20,
                  color: isReminder
                      ? AppColors.statusWarning
                      : AppColors.brandSecondary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (item.isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.statusError,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    if (isReminder && onTapFillJournal != null) ...[
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: onTapFillJournal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandPrimary,
                          foregroundColor: AppColors.textWhite,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 8,
                          ),
                          minimumSize: const Size(0, 36),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(999),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        child: const Text('Isi Jurnal'),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
