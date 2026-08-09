// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import 'ambulance_tracking_screen.dart';

/// Screen 16 — one large button that calls an ambulance to the user's
/// location. Deliberately the sparsest screen in the app: nothing here should
/// compete with the button.
class EmergencyScreen extends StatefulWidget {
  const EmergencyScreen({super.key});

  @override
  State<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends State<EmergencyScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _request() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AmbulanceTrackingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      title: 'emergency'.tr(),
      body: Column(
        children: [
          const Spacer(),
          Text(
            'emergency_prompt'.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.headingSm.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'emergency_prompt_sub'.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
            ),
          ),
          const Spacer(),

          // Expanding rings stand in for the drop shadow the flat design
          // doesn't allow, while still drawing the eye to the button.
          GestureDetector(
            onTap: _request,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) {
                return SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      _ring(0.0),
                      _ring(0.5),
                      child!,
                    ],
                  ),
                );
              },
              child: Container(
                width: 168,
                height: 168,
                decoration: const BoxDecoration(
                  color: AppColors.emergency,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'sos'.tr(),
                  style: AppTypography.headingLg.copyWith(
                    color: Colors.white,
                    fontSize: 40,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),

          DrCard(
            padding: const EdgeInsets.all(AppDimens.lg),
            child: Row(
              children: [
                Icon(
                  Iconsax.location,
                  size: AppDimens.iconMd,
                  color: AppColors.emergency,
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'current_location'.tr(),
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextMuted(context),
                        ),
                      ),
                      Text(
                        'هەولێر، شەقامی ٦٠ مەتری',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.getTextTitle(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.md),
          DrOutlineButton(
            label: 'call_ambulance'.tr(),
            icon: Iconsax.call,
            onPressed: _request,
          ),
          const SizedBox(height: AppDimens.bottomNavClearance),
        ],
      ),
    );
  }

  /// One expanding, fading ring. [offset] staggers the second ring by half a
  /// cycle so the pulse reads as continuous.
  Widget _ring(double offset) {
    final t = (_pulse.value + offset) % 1.0;
    final size = 168 + (92 * t);
    return Opacity(
      opacity: (1 - t) * 0.25,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.emergency,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
