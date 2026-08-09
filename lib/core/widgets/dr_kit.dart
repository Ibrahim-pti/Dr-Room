import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_typography.dart';

/// Shared building blocks for every screen.
///
/// Nothing in here casts a shadow: separation is carried by hairline borders
/// and surface contrast. Screens compose these instead of hand-rolling
/// containers, which is what keeps twenty screens looking like one app.

// ─────────────────────────────────────────────────────────────
// Layout
// ─────────────────────────────────────────────────────────────

/// Standard screen frame. Supplies the background, an optional [DrAppBar] and
/// a bottom-safe body.
class DrScaffold extends StatelessWidget {
  const DrScaffold({
    super.key,
    required this.body,
    this.title,
    this.appBar,
    this.showBack = true,
    this.actions,
    this.bottomBar,
    this.padded = true,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
  });

  final Widget body;

  /// Convenience: builds a [DrAppBar] with this title. Ignored when [appBar] is
  /// supplied.
  final String? title;
  final PreferredSizeWidget? appBar;
  final bool showBack;
  final List<Widget>? actions;

  /// Pinned to the bottom, outside the scrollable area.
  final Widget? bottomBar;

  /// Applies the standard horizontal screen padding to [body].
  final bool padded;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final bar = appBar ??
        (title == null
            ? null
            : DrAppBar(title: title!, showBack: showBack, actions: actions));

    return Scaffold(
      backgroundColor: backgroundColor ?? AppColors.getBackground(context),
      appBar: bar,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: SafeArea(
        top: bar == null,
        bottom: false,
        child: padded
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.screenPadding,
                ),
                child: body,
              )
            : body,
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}

/// Centred title with a back chevron that mirrors correctly in RTL.
class DrAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DrAppBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.actions,
    this.backgroundColor,
  });

  final String title;
  final bool showBack;
  final List<Widget>? actions;
  final Color? backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.getBackground(context),
      automaticallyImplyLeading: false,
      centerTitle: true,
      titleSpacing: 0,
      title: Text(
        title,
        style: AppTypography.headingSm.copyWith(
          color: AppColors.getTextTitle(context),
        ),
      ),
      leading: showBack && Navigator.of(context).canPop()
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              color: AppColors.getTextTitle(context),
              onPressed: () => Navigator.of(context).maybePop(),
            )
          : null,
      actions: [
        ...?actions,
        const SizedBox(width: AppDimens.sm),
      ],
    );
  }
}

/// Flat surface with a hairline outline — the base for every card in the app.
class DrCard extends StatelessWidget {
  const DrCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDimens.lg),
    this.margin,
    this.onTap,
    this.radius = AppDimens.radiusLg,
    this.color,
    this.borderColor,
    this.selected = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double radius;
  final Color? color;
  final Color? borderColor;

  /// Swaps the outline for the primary colour without moving anything, so
  /// selection never shifts the layout by a pixel.
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.getSurface(context),
        borderRadius: shape,
        border: Border.all(
          color: selected
              ? AppColors.primary
              : (borderColor ?? AppColors.getBorder(context)),
          width: selected ? 1.4 : AppDimens.borderWidth,
        ),
      ),
      child: child,
    );

    return Container(
      margin: margin,
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: shape,
                child: content,
              ),
            ),
    );
  }
}

/// Bold section title with an optional trailing action.
class DrSectionHeader extends StatelessWidget {
  const DrSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.only(bottom: AppDimens.md),
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTypography.labelLg.copyWith(
                color: AppColors.getTextTitle(context),
                fontSize: 17,
              ),
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Text(
                actionLabel!,
                style: AppTypography.labelSm.copyWith(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Buttons
// ─────────────────────────────────────────────────────────────

/// Full-width filled action. [loading] swaps the label for a spinner and
/// blocks taps so a double-submit can't slip through.
class DrButton extends StatelessWidget {
  const DrButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.loading = false,
    this.expanded = true,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expanded;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final button = ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: color == null
          ? null
          : ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              elevation: 0,
              shadowColor: Colors.transparent,
            ),
      child: loading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation(Colors.white),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppDimens.iconSm),
                  const SizedBox(width: AppDimens.sm),
                ],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined counterpart to [DrButton], for the secondary action in a pair.
class DrOutlineButton extends StatelessWidget {
  const DrOutlineButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppDimens.iconSm),
            const SizedBox(width: AppDimens.sm),
          ],
          Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );

    return expanded ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Pinned bottom action area — used by booking, cart and checkout so the
/// primary action never scrolls out of reach.
class DrBottomAction extends StatelessWidget {
  const DrBottomAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.screenPadding,
        AppDimens.md,
        AppDimens.screenPadding,
        AppDimens.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        border: Border(
          top: BorderSide(
            color: AppColors.getBorder(context),
            width: AppDimens.borderWidth,
          ),
        ),
      ),
      child: SafeArea(top: false, child: child),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Inputs
// ─────────────────────────────────────────────────────────────

/// Rounded search field with a leading magnifier and an optional filter square
/// beside it.
class DrSearchField extends StatelessWidget {
  const DrSearchField({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.onFilterTap,
    this.readOnly = false,
    this.onTap,
    this.autofocus = false,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterTap;

  /// Set when the field is only a tap target that opens a real search screen.
  final bool readOnly;
  final VoidCallback? onTap;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      onChanged: onChanged,
      readOnly: readOnly,
      onTap: onTap,
      autofocus: autofocus,
      style: AppTypography.bodyMd.copyWith(
        color: AppColors.getTextTitle(context),
      ),
      decoration: InputDecoration(
        hintText: hint,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: AppDimens.md),
        prefixIcon: Icon(
          Iconsax.search_normal_1,
          size: AppDimens.iconSm,
          color: AppColors.getTextMuted(context),
        ),
        prefixIconConstraints: const BoxConstraints(minWidth: 44),
      ),
    );

    if (onFilterTap == null) return field;

    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: AppDimens.md),
        _SquareIconButton(icon: Iconsax.filter, onTap: onFilterTap!),
      ],
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
          border: Border.all(
            color: AppColors.getBorder(context),
            width: AppDimens.borderWidth,
          ),
        ),
        child: Icon(
          icon,
          size: AppDimens.iconSm,
          color: AppColors.getTextSubtitle(context),
        ),
      ),
    );
  }
}

/// Underline tab strip used on the doctor and lab detail screens.
class DrTabs extends StatelessWidget {
  const DrTabs({
    super.key,
    required this.tabs,
    required this.current,
    required this.onChanged,
  });

  final List<String> tabs;
  final int current;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.getBorder(context),
            width: AppDimens.borderWidth,
          ),
        ),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final active = i == current;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: AppDimens.md),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: active ? AppColors.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[i],
                  textAlign: TextAlign.center,
                  style: (active ? AppTypography.labelMd : AppTypography.bodyMd)
                      .copyWith(
                    color: active
                        ? AppColors.primary
                        : AppColors.getTextMuted(context),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Horizontal pill selector (specialities, categories, filters).
class DrChipRow extends StatelessWidget {
  const DrChipRow({
    super.key,
    required this.items,
    required this.current,
    required this.onChanged,
  });

  final List<String> items;
  final int current;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppDimens.sm),
        itemBuilder: (context, i) {
          final active = i == current;
          return GestureDetector(
            onTap: () => onChanged(i),
            child: Container(
              alignment: Alignment.center,
              padding:
                  const EdgeInsets.symmetric(horizontal: AppDimens.lg),
              decoration: BoxDecoration(
                color: active
                    ? AppColors.primary
                    : AppColors.getSurface(context),
                borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                border: Border.all(
                  color: active
                      ? AppColors.primary
                      : AppColors.getBorder(context),
                  width: AppDimens.borderWidth,
                ),
              ),
              child: Text(
                items[i],
                style: AppTypography.labelSm.copyWith(
                  color: active
                      ? Colors.white
                      : AppColors.getTextSubtitle(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// − value + stepper used by the pharmacy and cart screens.
class DrQtyStepper extends StatelessWidget {
  const DrQtyStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        border: Border.all(
          color: AppColors.getBorder(context),
          width: AppDimens.borderWidth,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stepButton(
            context,
            Icons.remove_rounded,
            value > min ? () => onChanged(value - 1) : null,
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 36),
            alignment: Alignment.center,
            child: Text(
              '$value',
              style: AppTypography.labelMd.copyWith(
                color: AppColors.getTextTitle(context),
              ),
            ),
          ),
          _stepButton(
            context,
            Icons.add_rounded,
            value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }

  Widget _stepButton(BuildContext context, IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusMd),
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          size: AppDimens.iconSm,
          color: onTap == null
              ? AppColors.getTextMuted(context)
              : AppColors.primary,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Content
// ─────────────────────────────────────────────────────────────

/// Rounded image that resolves asset paths, absolute URLs and nulls without
/// the caller having to care which it got.
class DrThumb extends StatelessWidget {
  const DrThumb({
    super.key,
    this.path,
    this.size = AppDimens.listThumb,
    this.width,
    this.height,
    this.radius = AppDimens.radiusMd,
    this.fallbackIcon = Iconsax.image,
  });

  final String? path;
  final double size;
  final double? width;
  final double? height;
  final double radius;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final w = width ?? size;
    final h = height ?? size;

    Widget placeholder() => Container(
          width: w,
          height: h,
          color: AppColors.getSurfaceSecondary(context),
          alignment: Alignment.center,
          child: Icon(
            fallbackIcon,
            size: AppDimens.iconMd,
            color: AppColors.getTextMuted(context),
          ),
        );

    Widget image;
    final p = path;
    if (p == null || p.isEmpty) {
      image = placeholder();
    } else if (p.startsWith('http')) {
      image = CachedNetworkImage(
        imageUrl: p,
        width: w,
        height: h,
        fit: BoxFit.cover,
        placeholder: (_, __) => placeholder(),
        errorWidget: (_, __, ___) => placeholder(),
      );
    } else {
      image = Image.asset(
        p,
        width: w,
        height: h,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: w, height: h, child: image),
    );
  }
}

/// Circular profile image.
class DrAvatar extends StatelessWidget {
  const DrAvatar({super.key, this.path, this.size = AppDimens.avatarMd});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) {
    return DrThumb(
      path: path,
      size: size,
      radius: size / 2,
      fallbackIcon: Iconsax.user,
    );
  }
}

/// Amber star followed by the score, optionally with the review count.
class DrRating extends StatelessWidget {
  const DrRating({super.key, required this.rating, this.count, this.size = 14});

  final double rating;
  final int? count;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 3, color: AppColors.star),
        const SizedBox(width: AppDimens.xs),
        Text(
          rating.toStringAsFixed(1),
          style: AppTypography.labelSm.copyWith(
            color: AppColors.getTextTitle(context),
            fontSize: size - 1,
          ),
        ),
        if (count != null) ...[
          const SizedBox(width: AppDimens.xs),
          Text(
            '($count)',
            style: AppTypography.bodySm.copyWith(
              color: AppColors.getTextMuted(context),
              fontSize: size - 2,
            ),
          ),
        ],
      ],
    );
  }
}

/// The list row shared by doctors, nurses and labs: thumbnail, two lines of
/// text, a metadata line and an optional trailing widget.
class DrListRow extends StatelessWidget {
  const DrListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.imagePath,
    this.rating,
    this.meta,
    this.metaIcon,
    this.trailing,
    this.onTap,
    this.thumbRadius = AppDimens.radiusMd,
    this.circularThumb = false,
  });

  final String title;
  final String? subtitle;
  final String? imagePath;
  final double? rating;
  final String? meta;
  final IconData? metaIcon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double thumbRadius;
  final bool circularThumb;

  @override
  Widget build(BuildContext context) {
    return DrCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppDimens.md),
      margin: const EdgeInsets.only(bottom: AppDimens.md),
      child: Row(
        children: [
          DrThumb(
            path: imagePath,
            size: AppDimens.listThumb,
            radius: circularThumb ? AppDimens.listThumb / 2 : thumbRadius,
            fallbackIcon: Iconsax.user,
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.getTextTitle(context),
                    fontSize: 15,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.getTextSubtitle(context),
                    ),
                  ),
                ],
                if (rating != null || meta != null) ...[
                  const SizedBox(height: AppDimens.sm),
                  Row(
                    children: [
                      if (rating != null) DrRating(rating: rating!),
                      if (rating != null && meta != null)
                        const SizedBox(width: AppDimens.md),
                      if (meta != null) ...[
                        Icon(
                          metaIcon ?? Iconsax.location,
                          size: 13,
                          color: AppColors.getTextMuted(context),
                        ),
                        const SizedBox(width: AppDimens.xs),
                        Flexible(
                          child: Text(
                            meta!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.getTextMuted(context),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppDimens.sm),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Icon in a soft square above a label — the home services grid and the
/// medical-profile grid are both built from this.
class DrIconTile extends StatelessWidget {
  const DrIconTile({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.color,
    this.assetPath,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color;

  /// Preferred over [icon] when the design calls for one of the bundled
  /// artwork files.
  final String? assetPath;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? AppColors.primary;

    return DrCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        vertical: AppDimens.lg,
        horizontal: AppDimens.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppDimens.radiusMd),
            ),
            alignment: Alignment.center,
            child: assetPath != null
                ? Padding(
                    padding: const EdgeInsets.all(AppDimens.sm),
                    child: Image.asset(
                      assetPath!,
                      errorBuilder: (_, __, ___) =>
                          Icon(icon, color: tint, size: AppDimens.iconMd),
                    ),
                  )
                : Icon(icon, color: tint, size: AppDimens.iconMd),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSm.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label on one side, value on the other. Totals set [emphasized].
class DrKeyValueRow extends StatelessWidget {
  const DrKeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
    this.valueColor,
    this.padding =
        const EdgeInsets.symmetric(vertical: AppDimens.sm),
  });

  final String label;
  final String value;
  final bool emphasized;
  final Color? valueColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final labelStyle = emphasized
        ? AppTypography.labelLg.copyWith(color: AppColors.getTextTitle(context))
        : AppTypography.bodyMd
            .copyWith(color: AppColors.getTextSubtitle(context));
    final valueStyle = emphasized
        ? AppTypography.labelLg.copyWith(color: valueColor ?? AppColors.primary)
        : AppTypography.labelMd.copyWith(
            color: valueColor ?? AppColors.getTextTitle(context),
          );

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          const SizedBox(width: AppDimens.md),
          Text(value, style: valueStyle),
        ],
      ),
    );
  }
}

/// Tappable settings/profile row: icon, label, chevron.
class DrSettingsRow extends StatelessWidget {
  const DrSettingsRow({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.trailing,
    this.iconColor,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final Color? iconColor;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final tint = iconColor ?? AppColors.primary;

    return DrCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: AppDimens.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.md,
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppDimens.radiusSm + 2),
            ),
            child: Icon(icon, size: AppDimens.iconSm, color: tint),
          ),
          const SizedBox(width: AppDimens.md),
          Expanded(
            child: Text(
              label,
              style: AppTypography.labelMd.copyWith(
                color: AppColors.getTextTitle(context),
              ),
            ),
          ),
          if (trailing != null) trailing!,
          if (showChevron)
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.getTextMuted(context),
            ),
        ],
      ),
    );
  }
}

/// Shown wherever a list can legitimately come back empty.
class DrEmptyState extends StatelessWidget {
  const DrEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.getSurfaceSecondary(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 30,
                color: AppColors.getTextMuted(context),
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.labelLg.copyWith(
                color: AppColors.getTextTitle(context),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: AppDimens.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.getTextMuted(context),
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: AppDimens.xl),
              DrButton(
                label: actionLabel!,
                onPressed: onAction,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Small status pill (open/closed, confirmed/pending …).
class DrBadge extends StatelessWidget {
  const DrBadge({
    super.key,
    required this.label,
    this.color = AppColors.primary,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: AppDimens.xs + 1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Text(
        label,
        style: AppTypography.labelSm.copyWith(color: color, fontSize: 11),
      ),
    );
  }
}
