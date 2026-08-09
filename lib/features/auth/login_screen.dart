// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import 'otp_screen.dart';

/// Screen 03 — phone-number entry. The whole sign-in is the phone plus the
/// code that follows, so there is no separate registration screen: an unknown
/// number is registered when its code is verified.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLoggedIn});

  final void Function(String role) onLoggedIn;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  bool _valid = false;

  static const _dialCode = '+964';

  @override
  void initState() {
    super.initState();
    _phone.addListener(() {
      // Iraqi mobile numbers are 10 digits after the country code.
      final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
      final valid = digits.length >= 10;
      if (valid != _valid) setState(() => _valid = valid);
    });
  }

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _continue() {
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpScreen(
          phone: '$_dialCode $digits',
          onVerified: widget.onLoggedIn,
        ),
      ),
    );
  }

  void _notYetAvailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('coming_soon_msg'.tr())),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.xxxl),
        children: [
          const SizedBox(height: AppDimens.xxl),
          Text(
            'login_title'.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.headingMd.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            'login_subtitle'.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.xxxl),

          _phoneField(context),
          const SizedBox(height: AppDimens.xl),

          DrButton(
            label: 'continue_btn'.tr(),
            onPressed: _valid ? _continue : null,
          ),
          const SizedBox(height: AppDimens.xxl),

          _divider(context),
          const SizedBox(height: AppDimens.xl),

          Row(
            children: [
              Expanded(
                child: _SocialButton(
                  label: 'Google',
                  icon: Iconsax.global,
                  onTap: _notYetAvailable,
                ),
              ),
              const SizedBox(width: AppDimens.md),
              Expanded(
                child: _SocialButton(
                  label: 'Apple',
                  icon: Icons.apple_rounded,
                  onTap: _notYetAvailable,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.xxxl),

          Center(
            child: Text.rich(
              TextSpan(
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.getTextSubtitle(context),
                ),
                children: [
                  TextSpan(text: '${'login_no_account'.tr()} '),
                  TextSpan(
                    text: 'login_register_hint'.tr(),
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _phoneField(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.only(
        start: AppDimens.lg,
        end: AppDimens.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: _valid ? AppColors.primary : AppColors.getBorder(context),
          width: _valid ? 1.4 : AppDimens.borderWidth,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Iconsax.call,
            size: AppDimens.iconSm,
            color: AppColors.getTextMuted(context),
          ),
          const SizedBox(width: AppDimens.md),
          // The number itself always reads left-to-right, whatever the locale.
          Expanded(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: [
                  Text(
                    _dialCode,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.getTextTitle(context),
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Expanded(
                    child: TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(11),
                      ],
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.getTextTitle(context),
                        letterSpacing: 0.4,
                      ),
                      decoration: InputDecoration(
                        hintText: '750 123 4567',
                        hintStyle: AppTypography.bodyMd.copyWith(
                          color: AppColors.getTextMuted(context),
                        ),
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider(BuildContext context) {
    Widget line() => Expanded(
          child: Divider(color: AppColors.getBorder(context), thickness: 1),
        );
    return Row(
      children: [
        line(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
          child: Text(
            'login_or'.tr(),
            style: AppTypography.bodySm.copyWith(
              color: AppColors.getTextMuted(context),
            ),
          ),
        ),
        line(),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DrCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: AppDimens.iconMd,
              color: AppColors.getTextTitle(context)),
          const SizedBox(width: AppDimens.sm),
          Text(
            label,
            style: AppTypography.labelMd.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
        ],
      ),
    );
  }
}
