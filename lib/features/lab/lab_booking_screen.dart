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

/// Screen 10 — tick the tests, optionally ask for a home sample, confirm.
class LabBookingScreen extends StatefulWidget {
  const LabBookingScreen({super.key, required this.lab});

  final Lab lab;

  @override
  State<LabBookingScreen> createState() => _LabBookingScreenState();
}

class _LabBookingScreenState extends State<LabBookingScreen> {
  final _selected = <String>{};
  bool _homeSample = false;
  bool _submitting = false;

  /// Charged on top of the tests when a nurse has to collect the sample.
  static const int _homeSampleFee = 5000;

  int get _total {
    final tests = widget.lab.tests
        .where((t) => _selected.contains(t.id))
        .fold<int>(0, (sum, t) => sum + t.price);
    return tests + (_homeSample ? _homeSampleFee : 0);
  }

  void _toggle(String testId) {
    setState(() {
      if (!_selected.remove(testId)) _selected.add(testId);
    });
  }

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    // Stands in for the order request until the endpoint is wired up.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _submitting = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => DrSuccessScreen(
          title: 'lab_booked'.tr(),
          message: '${widget.lab.name} · '
              '${_selected.length} ${'selected_tests'.tr()}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lab = widget.lab;

    return DrScaffold(
      title: 'select_tests'.tr(),
      padded: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          AppDimens.sm,
          AppDimens.screenPadding,
          AppDimens.xxl,
        ),
        children: [
          Text(
            lab.name,
            style: AppTypography.labelLg.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.lg),

          ...lab.tests.map((t) {
            final checked = _selected.contains(t.id);
            return DrCard(
              selected: checked,
              margin: const EdgeInsets.only(bottom: AppDimens.sm),
              padding: const EdgeInsetsDirectional.only(
                start: AppDimens.lg,
                end: AppDimens.sm,
                top: AppDimens.xs,
                bottom: AppDimens.xs,
              ),
              onTap: () => _toggle(t.id),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      t.name,
                      style: AppTypography.bodyMd.copyWith(
                        color: AppColors.getTextTitle(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Text(
                    formatIqd(t.price),
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.getTextSubtitle(context),
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  Checkbox(
                    value: checked,
                    onChanged: (_) => _toggle(t.id),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: AppDimens.lg),
          DrCard(
            padding: const EdgeInsetsDirectional.only(
              start: AppDimens.lg,
              end: AppDimens.sm,
              top: AppDimens.sm,
              bottom: AppDimens.sm,
            ),
            child: Row(
              children: [
                Icon(
                  Iconsax.health,
                  size: AppDimens.iconSm,
                  color: AppColors.primary,
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'home_visit'.tr(),
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.getTextTitle(context),
                        ),
                      ),
                      Text(
                        '+ ${formatIqd(_homeSampleFee)}',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextMuted(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _homeSample,
                  onChanged: (v) => setState(() => _homeSample = v),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomBar: DrBottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrKeyValueRow(
              label: 'total'.tr(),
              value: formatIqd(_total),
              emphasized: true,
              padding: const EdgeInsets.only(bottom: AppDimens.md),
            ),
            DrButton(
              label: 'continue_btn'.tr(),
              loading: _submitting,
              onPressed: _selected.isEmpty ? null : _confirm,
            ),
          ],
        ),
      ),
    );
  }
}
