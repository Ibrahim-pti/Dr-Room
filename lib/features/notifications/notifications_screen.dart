// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/data/demo_catalog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';

/// Screen 18 — the notification feed.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _items = List.of(DemoCatalog.notifications);

  void _markAllRead() {
    setState(() {
      _items = _items
          .map(
            (n) => AppNotification(
              id: n.id,
              kind: n.kind,
              title: n.title,
              body: n.body,
              timeAgo: n.timeAgo,
            ),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasUnread = _items.any((n) => n.unread);

    return DrScaffold(
      title: 'notifications'.tr(),
      padded: false,
      actions: [
        if (hasUnread)
          TextButton(
            onPressed: _markAllRead,
            child: Text('mark_all_read'.tr()),
          ),
      ],
      body: _items.isEmpty
          ? DrEmptyState(
              icon: Iconsax.notification,
              title: 'no_notifications'.tr(),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.screenPadding,
                AppDimens.sm,
                AppDimens.screenPadding,
                AppDimens.xxl,
              ),
              itemCount: _items.length,
              itemBuilder: (context, i) => _NotificationTile(item: _items[i]),
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final AppNotification item;

  /// Icon and tint per event kind, so the feed is scannable at a glance.
  static ({IconData icon, Color color}) _style(NotifyKind kind) {
    switch (kind) {
      case NotifyKind.appointment:
        return (icon: Iconsax.calendar_1, color: AppColors.primary);
      case NotifyKind.labResult:
        return (icon: Iconsax.microscope, color: AppColors.success);
      case NotifyKind.medicine:
        return (icon: Iconsax.health, color: AppColors.warning);
      case NotifyKind.nurse:
        return (icon: Iconsax.profile_2user, color: AppColors.primaryLight);
      case NotifyKind.order:
        return (icon: Iconsax.bag_2, color: AppColors.emergency);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _style(item.kind);

    return DrCard(
      margin: const EdgeInsets.only(bottom: AppDimens.md),
      padding: const EdgeInsets.all(AppDimens.md),
      // Unread items pick up the primary outline instead of a fill, keeping
      // the row height identical to a read one.
      selected: item.unread,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: s.color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            child: Icon(s.icon, size: AppDimens.iconSm, color: s.color),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.getTextTitle(context),
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Text(
                      item.timeAgo,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.getTextMuted(context),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.xs),
                Text(
                  item.body,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.getTextSubtitle(context),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
