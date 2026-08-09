// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';
import 'dr_kit.dart';

/// Confirmation shown after a booking or an order.
///
/// Both flows would otherwise dead-end on the form they were submitted from,
/// leaving the user unsure whether anything happened.
class DrSuccessScreen extends StatelessWidget {
  const DrSuccessScreen({
    super.key,
    required this.title,
    this.message,
    this.actionLabel,
  });

  final String title;
  final String? message;

  /// Defaults to "back to home".
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 44,
                color: AppColors.success,
              ),
            ),
            const SizedBox(height: AppDimens.xxl),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.headingMd.copyWith(
                color: AppColors.getTextTitle(context),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppDimens.md),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.getTextSubtitle(context),
                ),
              ),
            ],
            const SizedBox(height: AppDimens.xxxl),
            DrButton(
              label: actionLabel ?? 'back_to_home'.tr(),
              // Unwinds the whole booking/checkout stack back to the shell.
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}
