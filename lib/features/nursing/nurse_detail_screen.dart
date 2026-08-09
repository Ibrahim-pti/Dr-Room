// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import '../../core/widgets/dr_success_screen.dart';

/// Screen 12 — a nurse's profile and the services they can be booked for.
class NurseDetailScreen extends StatefulWidget {
  const NurseDetailScreen({super.key, required this.nurse});

  final Nurse nurse;

  @override
  State<NurseDetailScreen> createState() => _NurseDetailScreenState();
}

class _NurseDetailScreenState extends State<NurseDetailScreen> {
  bool _favorite = false;
  final _selected = <String>{};
  bool _submitting = false;

  void _toggle(String service) {
    setState(() {
      if (!_selected.remove(service)) _selected.add(service);
    });
  }

  Future<void> _book() async {
    setState(() => _submitting = true);
    // Stands in for the booking request until the endpoint is wired up.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _submitting = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => DrSuccessScreen(
          title: 'nurse_booked'.tr(),
          message: '${widget.nurse.name} · '
              '${_selected.length} ${'services_count'.tr()}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.nurse;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 280,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  n.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    color: AppColors.getSurfaceSecondary(context),
                    alignment: Alignment.center,
                    child: Icon(
                      Iconsax.health,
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
                        _round(
                          context,
                          Icons.arrow_back_ios_new_rounded,
                          () => Navigator.of(context).maybePop(),
                        ),
                        const Spacer(),
                        _round(
                          context,
                          _favorite ? Icons.favorite : Icons.favorite_border,
                          () => setState(() => _favorite = !_favorite),
                          color: _favorite ? AppColors.error : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppDimens.xl),
                Text(
                  n.name,
                  style: AppTypography.headingSm.copyWith(
                    color: AppColors.getTextTitle(context),
                  ),
                ),
                const SizedBox(height: AppDimens.xs),
                Text(
                  '${n.yearsExperience} ${'years_experience'.tr()}',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.getTextSubtitle(context),
                  ),
                ),
                const SizedBox(height: AppDimens.md),
                Row(
                  children: [
                    DrRating(rating: n.rating, count: n.reviewCount),
                    const SizedBox(width: AppDimens.lg),
                    Icon(
                      Iconsax.location,
                      size: 14,
                      color: AppColors.getTextMuted(context),
                    ),
                    const SizedBox(width: AppDimens.xs),
                    Text(
                      n.city,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.getTextMuted(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimens.xxl),

                DrSectionHeader(title: 'select_nursing_services'.tr()),
                ...n.services.map((s) {
                  final checked = _selected.contains(s);
                  return DrCard(
                    selected: checked,
                    margin: const EdgeInsets.only(bottom: AppDimens.sm),
                    padding: const EdgeInsetsDirectional.only(
                      start: AppDimens.lg,
                      end: AppDimens.sm,
                      top: AppDimens.xs,
                      bottom: AppDimens.xs,
                    ),
                    onTap: () => _toggle(s),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            s,
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.getTextTitle(context),
                            ),
                          ),
                        ),
                        Checkbox(
                          value: checked,
                          onChanged: (_) => _toggle(s),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: AppDimens.xxl),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: DrBottomAction(
        child: DrButton(
          label: 'book_appointment'.tr(),
          loading: _submitting,
          onPressed: _selected.isEmpty ? null : _book,
        ),
      ),
    );
  }

  Widget _round(
    BuildContext context,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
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
        child: Icon(icon, size: 18, color: color ?? AppColors.textDark),
      ),
    );
  }
}
