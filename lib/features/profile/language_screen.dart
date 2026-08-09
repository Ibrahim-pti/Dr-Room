// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';

/// Language picker for the three locales the app ships with.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const _locales = <({Locale locale, String labelKey, String native})>[
    (locale: Locale('ckb'), labelKey: 'lang_kurdish', native: 'کوردی'),
    (locale: Locale('ar'), labelKey: 'lang_arabic', native: 'العربية'),
    (locale: Locale('en'), labelKey: 'lang_english', native: 'English'),
  ];

  @override
  Widget build(BuildContext context) {
    final current = context.locale;

    return DrScaffold(
      title: 'select_language'.tr(),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.sm),
        children: _locales.map((entry) {
          final selected = entry.locale.languageCode == current.languageCode;
          return DrCard(
            selected: selected,
            margin: const EdgeInsets.only(bottom: AppDimens.sm),
            onTap: () => context.setLocale(entry.locale),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        entry.labelKey.tr(),
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.getTextTitle(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.native,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextMuted(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary,
                    size: AppDimens.iconMd,
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
