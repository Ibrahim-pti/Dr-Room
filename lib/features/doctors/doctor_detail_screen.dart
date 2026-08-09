// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import 'booking_screen.dart';

/// Screen 06 — doctor profile: hero photo, identity card, biography and the
/// services the doctor offers.
class DoctorDetailScreen extends StatefulWidget {
  const DoctorDetailScreen({super.key, required this.doctor});

  final Doctor doctor;

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  bool _favorite = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(
            image: d.image,
            favorite: _favorite,
            onFavorite: () => setState(() => _favorite = !_favorite),
          ),
          Transform.translate(
            offset: const Offset(0, -AppDimens.xxl),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _IdentityCard(doctor: d),
                  const SizedBox(height: AppDimens.xxl),

                  DrSectionHeader(title: 'about_doctor'.tr()),
                  Text(
                    d.about,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.getTextSubtitle(context),
                      height: 1.75,
                    ),
                  ),
                  const SizedBox(height: AppDimens.xxl),

                  DrSectionHeader(title: 'dd_services'.tr()),
                  ...d.services.map(
                    (s) => DrSettingsRow(
                      icon: Iconsax.health,
                      label: s,
                      onTap: () => _book(context),
                    ),
                  ),
                  const SizedBox(height: AppDimens.xxl),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: DrBottomAction(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'consultation_price'.tr(),
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.getTextMuted(context),
                    ),
                  ),
                  Text(
                    formatIqd(d.fee),
                    style: AppTypography.labelLg
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.lg),
            Expanded(
              flex: 2,
              child: DrButton(
                label: 'book_appointment'.tr(),
                onPressed: () => _book(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _book(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookingScreen(doctor: widget.doctor)),
    );
  }
}

/// Full-bleed photo with the back and favourite controls floating on top.
class _Hero extends StatelessWidget {
  const _Hero({
    required this.image,
    required this.favorite,
    required this.onFavorite,
  });

  final String image;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            image,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Container(
              color: AppColors.getSurfaceSecondary(context),
              alignment: Alignment.center,
              child: Icon(
                Iconsax.user,
                size: 56,
                color: AppColors.getTextMuted(context),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.screenPadding,
                vertical: AppDimens.sm,
              ),
              child: Row(
                children: [
                  _CircleButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  _CircleButton(
                    icon: favorite ? Icons.favorite : Icons.favorite_border,
                    iconColor: favorite ? AppColors.error : null,
                    onTap: onFavorite,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: iconColor ?? AppColors.textDark),
      ),
    );
  }
}

/// The card that overlaps the hero photo: name, speciality, rating and the two
/// contact actions.
class _IdentityCard extends StatelessWidget {
  const _IdentityCard({required this.doctor});

  final Doctor doctor;

  @override
  Widget build(BuildContext context) {
    return DrCard(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            doctor.name,
            style: AppTypography.headingSm.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          Text(
            doctor.speciality,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            children: [
              DrRating(rating: doctor.rating, count: doctor.reviewCount),
              const SizedBox(width: AppDimens.lg),
              Icon(
                Iconsax.location,
                size: 14,
                color: AppColors.getTextMuted(context),
              ),
              const SizedBox(width: AppDimens.xs),
              Text(
                doctor.city,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.getTextMuted(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.lg),
          Row(
            children: [
              Expanded(
                child: _StatChip(
                  icon: Iconsax.calendar_1,
                  label: 'dd_years_exp'.tr(),
                  value: '${doctor.yearsExperience}',
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: _StatChip(
                  icon: Iconsax.profile_2user,
                  label: 'dd_reviews'.tr(),
                  value: '${doctor.reviewCount}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.getSurfaceSecondary(context),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, size: AppDimens.iconSm, color: AppColors.primary),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.getTextTitle(context),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.getTextMuted(context),
                    fontSize: 11,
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
