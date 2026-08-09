// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/data/catalog_models.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import 'cart_screen.dart';

/// Screen 14 — a single medicine, with the quantity chosen before it goes in
/// the basket.
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.medicine});

  final Medicine medicine;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _qty = 1;

  void _addToCart() {
    final m = widget.medicine;
    final cart = context.read<CartProvider>();
    cart.setServiceType('pharmacy', extraFee: cart.extraFee);
    cart.addItem(
      CartItem(
        id: m.id,
        name: m.name,
        price: m.price.toDouble(),
        quantity: _qty,
        extraData: {'image': m.image, 'form': m.form},
      ),
    );

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CartScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.medicine;

    return DrScaffold(
      title: m.name,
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
            padding: const EdgeInsets.all(AppDimens.xxl),
            child: Center(
              child: DrThumb(
                path: m.image,
                width: double.infinity,
                height: 180,
                radius: AppDimens.radiusMd,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.xl),

          Text(
            m.name,
            style: AppTypography.headingSm.copyWith(
              color: AppColors.getTextTitle(context),
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          Text(
            m.form,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.getTextMuted(context),
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Text(
            formatIqd(m.price),
            style: AppTypography.headingSm.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppDimens.xxl),

          DrSectionHeader(title: 'about'.tr()),
          Text(
            m.description,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.getTextSubtitle(context),
              height: 1.75,
            ),
          ),
        ],
      ),
      bottomBar: DrBottomAction(
        child: Row(
          children: [
            DrQtyStepper(
              value: _qty,
              onChanged: (v) => setState(() => _qty = v),
            ),
            const SizedBox(width: AppDimens.lg),
            Expanded(
              child: DrButton(
                label: 'add_to_cart'.tr(),
                onPressed: _addToCart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
