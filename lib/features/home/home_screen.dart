// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/demo_catalog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import '../doctors/doctor_detail_screen.dart';
import '../doctors/doctors_screen.dart';
import '../emergency/emergency_screen.dart';
import '../lab/labs_screen.dart';
import '../notifications/notifications_screen.dart';
import '../nursing/nurses_screen.dart';
import '../pharmacy/pharmacy_screen.dart';
import '../profile/medical_profile_screen.dart';

/// Screen 04 — the landing tab: greeting, search, emergency shortcut, the
/// services grid and a preview of the top-rated doctors.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      padded: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          AppDimens.sm,
          AppDimens.screenPadding,
          AppDimens.bottomNavClearance,
        ),
        children: [
          const _Header(),
          const SizedBox(height: AppDimens.xl),

          DrSearchField(
            hint: 'home_search_hint'.tr(),
            readOnly: true,
            onTap: () => _open(context, const DoctorsScreen()),
          ),
          const SizedBox(height: AppDimens.xl),

          const _EmergencyBanner(),
          const SizedBox(height: AppDimens.xxl),

          DrSectionHeader(title: 'home_services'.tr()),
          const _ServicesGrid(),
          const SizedBox(height: AppDimens.xxl),

          DrSectionHeader(
            title: 'top_doctors'.tr(),
            actionLabel: 'see_all'.tr(),
            onAction: () => _open(context, const DoctorsScreen()),
          ),
          ...DemoCatalog.doctors.take(3).map(
                (d) => DrListRow(
                  title: d.name,
                  subtitle: d.speciality,
                  imagePath: d.image,
                  rating: d.rating,
                  meta: d.city,
                  circularThumb: true,
                  onTap: () => _open(context, DoctorDetailScreen(doctor: d)),
                ),
              ),
        ],
      ),
    );
  }

  static void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }
}

/// Avatar and greeting at the start of the row, notifications at the end —
/// the order flips automatically for LTR locales.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const DrAvatar(
          path: 'assets/images/doctor2.png',
          size: AppDimens.avatarSm + 4,
        ),
        const SizedBox(width: AppDimens.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${_greetingKey().tr()}، هیوا',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMd.copyWith(
                  color: AppColors.getTextTitle(context),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    Iconsax.location,
                    size: 13,
                    color: AppColors.getTextMuted(context),
                  ),
                  const SizedBox(width: AppDimens.xs),
                  Text(
                    'هەولێر',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.getTextMuted(context),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _NotificationButton(
          unread: DemoCatalog.notifications.where((n) => n.unread).length,
        ),
      ],
    );
  }

  static String _greetingKey() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'good_morning';
    if (hour < 17) return 'good_afternoon';
    return 'good_evening';
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const NotificationsScreen()),
      ),
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: AppColors.getBorder(context),
            width: AppDimens.borderWidth,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Iconsax.notification,
              size: AppDimens.iconSm,
              color: AppColors.getTextTitle(context),
            ),
            if (unread > 0)
              PositionedDirectional(
                top: 11,
                end: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.error,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.getSurface(context),
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The one place in the app that uses the emergency red, so the colour keeps
/// its meaning.
class _EmergencyBanner extends StatelessWidget {
  const _EmergencyBanner();

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const EmergencyScreen()),
      ),
      borderRadius: BorderRadius.circular(AppDimens.radiusXl),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.lg),
        decoration: BoxDecoration(
          color: AppColors.emergency,
          borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'emergency'.tr(),
                    style: AppTypography.headingSm.copyWith(
                      color: Colors.white,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: AppDimens.xs),
                  Text(
                    'home_emergency_sub'.tr(),
                    style: AppTypography.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                  const SizedBox(height: AppDimens.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.md,
                      vertical: AppDimens.xs + 1,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius:
                          BorderRadius.circular(AppDimens.radiusPill),
                    ),
                    child: Text(
                      '24/7',
                      style: AppTypography.labelSm.copyWith(
                        color: Colors.white,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.md),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppDimens.radiusLg),
              ),
              child: const Icon(
                Iconsax.truck_fast,
                color: Colors.white,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicesGrid extends StatelessWidget {
  const _ServicesGrid();

  @override
  Widget build(BuildContext context) {
    final services = <_Service>[
      _Service(Iconsax.profile_2user, 'cat_doctor', () => const DoctorsScreen()),
      _Service(Iconsax.microscope, 'cat_lab', () => const LabsScreen()),
      _Service(Iconsax.shop, 'cat_pharmacy', () => const PharmacyScreen()),
      _Service(Iconsax.health, 'cat_nursing', () => const NursesScreen()),
      _Service(Iconsax.truck_fast, 'cat_ambulance',
          () => const EmergencyScreen()),
      _Service(Iconsax.folder_2, 'medical_records',
          () => const MedicalProfileScreen()),
      _Service(Iconsax.scan, 'cat_xray', null),
      _Service(Iconsax.document_text, 'cat_news', null),
      _Service(Iconsax.task_square, 'cat_more', null),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: services.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppDimens.md,
        crossAxisSpacing: AppDimens.md,
        childAspectRatio: 0.98,
      ),
      itemBuilder: (context, i) {
        final s = services[i];
        return DrIconTile(
          icon: s.icon,
          label: s.labelKey.tr(),
          onTap: () {
            final builder = s.builder;
            if (builder == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('coming_soon_msg'.tr())),
              );
              return;
            }
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => builder()));
          },
        );
      },
    );
  }
}

class _Service {
  const _Service(this.icon, this.labelKey, this.builder);

  final IconData icon;
  final String labelKey;

  /// Null until the feature behind the tile exists.
  final Widget Function()? builder;
}
