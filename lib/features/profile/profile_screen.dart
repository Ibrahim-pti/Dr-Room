// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_provider.dart';
import '../../core/widgets/dr_kit.dart';
import '../notifications/notifications_screen.dart';
import 'language_screen.dart';
import 'medical_profile_screen.dart';

/// Screen 20 — account and app settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.onLoggedOut});

  final VoidCallback onLoggedOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _theme = ThemeProvider();

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('log_out'.tr()),
        content: Text('logout_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('dd_later'.tr()),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text('log_out'.tr()),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_role');
    widget.onLoggedOut();
  }

  void _soon() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('coming_soon_msg'.tr())),
    );
  }

  void _open(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      title: 'profile'.tr(),
      showBack: false,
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
            onTap: _soon,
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
                        style: AppTypography.labelLg.copyWith(
                          color: AppColors.getTextTitle(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          '+964 750 123 4567',
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.getTextSubtitle(context),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.getTextMuted(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.xxl),

          DrSettingsRow(
            icon: Iconsax.user,
            label: 'personal_information'.tr(),
            onTap: _soon,
          ),
          DrSettingsRow(
            icon: Iconsax.folder_2,
            label: 'medical_profile'.tr(),
            onTap: () => _open(const MedicalProfileScreen()),
          ),
          DrSettingsRow(
            icon: Iconsax.notification,
            label: 'notifications'.tr(),
            onTap: () => _open(const NotificationsScreen()),
          ),
          DrSettingsRow(
            icon: Iconsax.language_square,
            label: 'language'.tr(),
            onTap: () => _open(const LanguageScreen()),
            trailing: Padding(
              padding: const EdgeInsetsDirectional.only(end: AppDimens.sm),
              child: Text(
                'current_lang_code'.tr(),
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.getTextMuted(context),
                ),
              ),
            ),
          ),

          // The switch is the control, so the row itself isn't tappable and
          // there's no chevron promising a screen that doesn't exist.
          ValueListenableBuilder<ThemeMode>(
            valueListenable: _theme.themeModeNotifier,
            builder: (context, mode, _) => DrSettingsRow(
              icon: Iconsax.shield_tick,
              label: 'dark_mode'.tr(),
              showChevron: false,
              trailing: Switch(
                value: mode == ThemeMode.dark,
                onChanged: (_) => _theme.toggleTheme(),
              ),
            ),
          ),

          DrSettingsRow(
            icon: Iconsax.message_question,
            label: 'help_and_support'.tr(),
            onTap: _soon,
          ),
          DrSettingsRow(
            icon: Iconsax.info_circle,
            label: 'about_app'.tr(),
            onTap: _soon,
          ),

          const SizedBox(height: AppDimens.xxl),
          DrSettingsRow(
            icon: Iconsax.logout,
            label: 'log_out'.tr(),
            iconColor: AppColors.error,
            showChevron: false,
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }
}
