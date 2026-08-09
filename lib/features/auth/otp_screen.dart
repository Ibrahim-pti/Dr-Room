import 'dart:async';

// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';

/// Verification step promised by the login screen's subtitle.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone, required this.onVerified});

  final String phone;
  final void Function(String role) onVerified;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 60;
  bool _verifying = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _verify() async {
    if (_code.text.length < 4) return;
    setState(() => _verifying = true);
    // Stands in for the verification request until the endpoint is wired up.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _verifying = false);
    widget.onVerified('patient');
  }

  @override
  Widget build(BuildContext context) {
    final base = PinTheme(
      width: 58,
      height: 58,
      textStyle: AppTypography.headingSm.copyWith(
        color: AppColors.getTextTitle(context),
      ),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: AppColors.getBorder(context),
          width: AppDimens.borderWidth,
        ),
      ),
    );

    return DrScaffold(
      title: 'verify_phone'.tr(),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.xxl),
        children: [
          Text(
            'code_sent_to'.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              widget.phone,
              textAlign: TextAlign.center,
              style: AppTypography.labelLg.copyWith(color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppDimens.xxxl),

          Directionality(
            textDirection: TextDirection.ltr,
            child: Pinput(
              controller: _code,
              length: 4,
              defaultPinTheme: base,
              focusedPinTheme: base.copyWith(
                decoration: base.decoration!.copyWith(
                  border: Border.all(color: AppColors.primary, width: 1.4),
                ),
              ),
              submittedPinTheme: base.copyWith(
                decoration: base.decoration!.copyWith(
                  color: AppColors.primarySoft,
                  border: Border.all(color: AppColors.primary, width: 1.4),
                ),
              ),
              onCompleted: (_) => _verify(),
            ),
          ),
          const SizedBox(height: AppDimens.xxxl),

          DrButton(
            label: 'verify'.tr(),
            loading: _verifying,
            onPressed: _verify,
          ),
          const SizedBox(height: AppDimens.xl),

          Center(
            child: _secondsLeft > 0
                ? Text(
                    '${'otp_resend_in'.tr()} 00:${_secondsLeft.toString().padLeft(2, '0')}',
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.getTextMuted(context),
                    ),
                  )
                : TextButton(
                    onPressed: _startCountdown,
                    child: Text('resend_code'.tr()),
                  ),
          ),
        ],
      ),
    );
  }
}
