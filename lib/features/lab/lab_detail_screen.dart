// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import 'lab_booking_screen.dart';

/// Screen 09 — a laboratory's profile: its test menu and its details.
class LabDetailScreen extends StatefulWidget {
  const LabDetailScreen({super.key, required this.lab});

  final Lab lab;

  @override
  State<LabDetailScreen> createState() => _LabDetailScreenState();
}

class _LabDetailScreenState extends State<LabDetailScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final lab = widget.lab;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _LabHero(image: lab.image),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppDimens.lg),
                Text(
                  lab.name,
                  style: AppTypography.headingSm.copyWith(
                    color: AppColors.getTextTitle(context),
                  ),
                ),
                const SizedBox(height: AppDimens.sm),
                Row(
                  children: [
                    DrRating(rating: lab.rating, count: lab.reviewCount),
                    const SizedBox(width: AppDimens.lg),
                    Icon(
                      Iconsax.location,
                      size: 14,
                      color: AppColors.getTextMuted(context),
                    ),
                    const SizedBox(width: AppDimens.xs),
                    Expanded(
                      child: Text(
                        lab.city,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextMuted(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.lg),
                Row(
                  children: [
                    DrBadge(label: 'iso_15189'.tr()),
                    const SizedBox(width: AppDimens.sm),
                    DrBadge(
                      label: 'same_day_result'.tr(),
                      color: AppColors.success,
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.xl),

                DrTabs(
                  tabs: ['available_tests'.tr(), 'about_lab'.tr()],
                  current: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: AppDimens.lg),

                if (_tab == 0)
                  ...lab.tests.map(
                    (t) => DrCard(
                      margin: const EdgeInsets.only(bottom: AppDimens.sm),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.lg,
                        vertical: AppDimens.md,
                      ),
                      child: DrKeyValueRow(
                        label: t.name,
                        value: formatIqd(t.price),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  )
                else
                  Text(
                    lab.about,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.getTextSubtitle(context),
                      height: 1.75,
                    ),
                  ),
                const SizedBox(height: AppDimens.xxl),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DrBottomAction(
        child: DrButton(
          label: 'book_test'.tr(),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => LabBookingScreen(lab: lab)),
          ),
        ),
      ),
    );
  }
}

class _LabHero extends StatelessWidget {
  const _LabHero({required this.image});

  final String image;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 220,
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
                Iconsax.microscope,
                size: 48,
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
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: InkWell(
                  onTap: () => Navigator.of(context).maybePop(),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
