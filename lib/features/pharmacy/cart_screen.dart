// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/data/catalog_models.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import '../../core/widgets/dr_success_screen.dart';

/// Screen 15 — the basket and its totals, ending in the order confirmation.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _submitting = false;

  /// Flat delivery charge applied whenever the basket has anything in it.
  static const int _deliveryFee = 2000;

  Future<void> _placeOrder() async {
    setState(() => _submitting = true);
    // Stands in for the order request until the endpoint is wired up.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    context.read<CartProvider>().clearCart();
    setState(() => _submitting = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => DrSuccessScreen(
          title: 'order_placed'.tr(),
          message: 'order_success_msg'.tr(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final subtotal = cart.subtotal.round();
    final total = items.isEmpty ? 0 : subtotal + _deliveryFee;

    if (items.isEmpty) {
      return DrScaffold(
        title: 'checkout'.tr(),
        body: DrEmptyState(
          icon: Iconsax.bag_2,
          title: 'cart_empty'.tr(),
          message: 'cart_empty_sub'.tr(),
          actionLabel: 'back_to_home'.tr(),
          onAction: () => Navigator.of(context).maybePop(),
        ),
      );
    }

    return DrScaffold(
      title: 'checkout'.tr(),
      padded: false,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.screenPadding,
          AppDimens.sm,
          AppDimens.screenPadding,
          AppDimens.xxl,
        ),
        children: [
          ...items.map(
            (item) => DrCard(
              margin: const EdgeInsets.only(bottom: AppDimens.md),
              padding: const EdgeInsets.all(AppDimens.md),
              child: Row(
                children: [
                  DrThumb(
                    path: item.extraData?['image'] as String?,
                    size: AppDimens.listThumb,
                    fallbackIcon: Iconsax.health,
                  ),
                  const SizedBox(width: AppDimens.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.getTextTitle(context),
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          formatIqd(item.price),
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimens.sm),
                  DrQtyStepper(
                    value: item.quantity,
                    min: 0,
                    onChanged: (v) => cart.setQuantity(item.id, v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimens.lg),

          DrCard(
            child: Column(
              children: [
                DrKeyValueRow(
                  label: 'subtotal'.tr(),
                  value: formatIqd(subtotal),
                ),
                DrKeyValueRow(
                  label: 'delivery_fee'.tr(),
                  value: formatIqd(_deliveryFee),
                ),
                Divider(
                  color: AppColors.getDivider(context),
                  height: AppDimens.xl,
                ),
                DrKeyValueRow(
                  label: 'total'.tr(),
                  value: formatIqd(total),
                  emphasized: true,
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomBar: DrBottomAction(
        child: DrButton(
          label: 'place_order'.tr(),
          loading: _submitting,
          onPressed: _placeOrder,
        ),
      ),
    );
  }
}
