// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/dr_room_fonts.dart';
import '../../core/widgets/dr_kit.dart';

/// Screen 02 — welcome carousel shown once, before the first login.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = <_OnboardingPage>[
    _OnboardingPage(
      image: 'assets/images/doctor1.png',
      titleKey: 'onb_1_title',
      bodyKey: 'onb_1_body',
    ),
    _OnboardingPage(
      image: 'assets/images/lab1.jpg',
      titleKey: 'onb_2_title',
      bodyKey: 'onb_2_body',
    ),
    _OnboardingPage(
      image: 'assets/images/medicine.png',
      titleKey: 'onb_3_title',
      bodyKey: 'onb_3_body',
    ),
  ];

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      widget.onFinished();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      padded: false,
      body: Column(
        children: [
          const SizedBox(height: AppDimens.xxl),
          _brand(context),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => _PageBody(page: _pages[i]),
            ),
          ),
          SmoothPageIndicator(
            controller: _controller,
            count: _pages.length,
            effect: const ExpandingDotsEffect(
              dotHeight: 7,
              dotWidth: 7,
              expansionFactor: 3.4,
              spacing: 6,
              activeDotColor: AppColors.primary,
              dotColor: AppColors.primarySoft,
            ),
          ),
          const SizedBox(height: AppDimens.xxl),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenPadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: DrOutlineButton(
                    label: 'onb_skip'.tr(),
                    onPressed: widget.onFinished,
                  ),
                ),
                const SizedBox(width: AppDimens.md),
                Expanded(
                  child: DrButton(
                    label: _isLast ? 'get_started'.tr() : 'continue_btn'.tr(),
                    onPressed: _next,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.xl),
          const SafeArea(top: false, child: SizedBox.shrink()),
        ],
      ),
    );
  }

  /// Wordmark matching the splash screen, so the two reads as one app.
  Widget _brand(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          Text(
            'onb_welcome'.tr(),
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Dr',
                style: GoogleFonts.poppins(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.getTextTitle(context),
                  letterSpacing: -0.8,
                  height: 1,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'Room',
                style: GoogleFonts.poppins(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                  letterSpacing: -0.8,
                  height: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.image,
    required this.titleKey,
    required this.bodyKey,
  });

  final String image;
  final String titleKey;
  final String bodyKey;
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.screenPadding,
        vertical: AppDimens.xl,
      ),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: DrThumb(
                path: page.image,
                width: double.infinity,
                height: double.infinity,
                radius: AppDimens.radiusXxl,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.xxl),
          Text(
            page.titleKey.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.headingMd.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            page.bodyKey.tr(),
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
            ),
          ),
        ],
      ),
    );
  }
}
