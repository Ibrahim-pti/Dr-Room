// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../core/data/catalog_models.dart';
import '../../core/data/demo_catalog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import '../../core/widgets/dr_success_screen.dart';

/// Screen 07 — pick a day and a time, then confirm.
class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.doctor});

  final Doctor doctor;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  /// Two weeks of availability starting today.
  late final List<DateTime> _days = List.generate(
    14,
    (i) => DateUtils.dateOnly(DateTime.now().add(Duration(days: i))),
  );

  int _dayIndex = 0;
  String? _slot;
  bool _submitting = false;

  bool get _canConfirm => _slot != null;

  Future<void> _confirm() async {
    setState(() => _submitting = true);
    // Stands in for the booking request until the endpoint is wired up.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _submitting = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => DrSuccessScreen(
          title: 'dd_booked'.tr(),
          message: '${widget.doctor.name} · '
              '${_weekdayLabel(_days[_dayIndex])} ${_days[_dayIndex].day} · $_slot',
        ),
      ),
    );
  }

  static String _weekdayLabel(DateTime d) => 'wd_${d.weekday}'.tr();

  @override
  Widget build(BuildContext context) {
    final d = widget.doctor;

    return DrScaffold(
      title: 'book_appointment'.tr(),
      padded: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          AppDimens.sm,
          AppDimens.screenPadding,
          AppDimens.xxl,
        ),
        children: [
          DrCard(
            padding: const EdgeInsets.all(AppDimens.md),
            child: Row(
              children: [
                DrAvatar(path: d.image, size: AppDimens.avatarMd),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        d.name,
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.getTextTitle(context),
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.speciality,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.getTextSubtitle(context),
                        ),
                      ),
                    ],
                  ),
                ),
                DrRating(rating: d.rating),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.xxl),

          DrSectionHeader(title: 'select_date'.tr()),
          _DayStrip(
            days: _days,
            selected: _dayIndex,
            onSelected: (i) => setState(() => _dayIndex = i),
          ),
          const SizedBox(height: AppDimens.xxl),

          DrSectionHeader(title: 'select_time'.tr()),
          _SlotGrid(
            slots: DemoCatalog.timeSlots,
            selected: _slot,
            onSelected: (s) => setState(() => _slot = s),
          ),
        ],
      ),
      bottomBar: DrBottomAction(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DrKeyValueRow(
              label: 'consultation_price'.tr(),
              value: formatIqd(d.fee),
              emphasized: true,
              padding: const EdgeInsets.only(bottom: AppDimens.md),
            ),
            DrButton(
              label: 'dd_confirm'.tr(),
              loading: _submitting,
              onPressed: _canConfirm ? _confirm : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Horizontal day picker: weekday abbreviation above the day number.
class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.days,
    required this.selected,
    required this.onSelected,
  });

  final List<DateTime> days;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppDimens.sm),
        itemBuilder: (context, i) {
          final active = i == selected;
          final day = days[i];
          return GestureDetector(
            onTap: () => onSelected(i),
            child: Container(
              width: 62,
              decoration: BoxDecoration(
                color: active
                    ? AppColors.primary
                    : AppColors.getSurface(context),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                border: Border.all(
                  color: active
                      ? AppColors.primary
                      : AppColors.getBorder(context),
                  width: AppDimens.borderWidth,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'wd_${day.weekday}'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySm.copyWith(
                      fontSize: 10,
                      color: active
                          ? Colors.white.withValues(alpha: 0.9)
                          : AppColors.getTextMuted(context),
                    ),
                  ),
                  const SizedBox(height: AppDimens.xs),
                  Text(
                    '${day.day}',
                    style: AppTypography.labelLg.copyWith(
                      color: active
                          ? Colors.white
                          : AppColors.getTextTitle(context),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SlotGrid extends StatelessWidget {
  const _SlotGrid({
    required this.slots,
    required this.selected,
    required this.onSelected,
  });

  final List<String> slots;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: slots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppDimens.md,
        crossAxisSpacing: AppDimens.md,
        childAspectRatio: 2.5,
      ),
      itemBuilder: (context, i) {
        final slot = slots[i];
        final active = slot == selected;
        return GestureDetector(
          onTap: () => onSelected(slot),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color:
                  active ? AppColors.primary : AppColors.getSurface(context),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              border: Border.all(
                color: active
                    ? AppColors.primary
                    : AppColors.getBorder(context),
                width: AppDimens.borderWidth,
              ),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                slot,
                style: AppTypography.labelMd.copyWith(
                  color:
                      active ? Colors.white : AppColors.getTextTitle(context),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
