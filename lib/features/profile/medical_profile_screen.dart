// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';

/// Screen 19 — the patient's health record, split into the categories the
/// record is filed under.
class MedicalProfileScreen extends StatelessWidget {
  const MedicalProfileScreen({super.key});

  static const _tiles = <({IconData icon, String labelKey})>[
    (icon: Iconsax.user, labelKey: 'personal_info'),
    (icon: Iconsax.calendar_1, labelKey: 'my_appointments'),
    (icon: Iconsax.microscope, labelKey: 'lab_results'),
    (icon: Iconsax.health, labelKey: 'prescriptions'),
    (icon: Iconsax.scan, labelKey: 'x_rays'),
    (icon: Iconsax.folder_2, labelKey: 'medical_records'),
    (icon: Iconsax.heart, labelKey: 'blood_type'),
    (icon: Iconsax.shield_tick, labelKey: 'allergies'),
  ];

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      title: 'medical_profile'.tr(),
      padded: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          AppDimens.sm,
          AppDimens.screenPadding,
          AppDimens.bottomNavClearance,
        ),
        children: [
          DrCard(
            child: Row(
              children: [
                const DrAvatar(
                  path: 'assets/images/doctor2.png',
                  size: AppDimens.avatarLg,
                ),
                const SizedBox(width: AppDimens.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'هیوا محمد',
                        style: AppTypography.headingSm.copyWith(
                          color: AppColors.getTextTitle(context),
                        ),
                      ),
                      const SizedBox(height: AppDimens.xs),
                      Text(
                        '٢٨ ${'years'.tr()}',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextSubtitle(context),
                        ),
                      ),
                    ],
                  ),
                ),
                DrBadge(label: 'O+'),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.xxl),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _tiles.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppDimens.md,
              crossAxisSpacing: AppDimens.md,
              childAspectRatio: 1.55,
            ),
            itemBuilder: (context, i) {
              final t = _tiles[i];
              return DrIconTile(
                icon: t.icon,
                label: t.labelKey.tr(),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('coming_soon_msg'.tr())),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
