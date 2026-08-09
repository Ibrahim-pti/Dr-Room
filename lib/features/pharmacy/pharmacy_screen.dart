// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:provider/provider.dart';

import '../../core/data/catalog_models.dart';
import '../../core/data/demo_catalog.dart';
import '../../core/providers/cart_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';
import 'cart_screen.dart';
import 'product_detail_screen.dart';

/// Screen 13 — the medicine catalogue.
class PharmacyScreen extends StatefulWidget {
  const PharmacyScreen({super.key});

  @override
  State<PharmacyScreen> createState() => _PharmacyScreenState();
}

class _PharmacyScreenState extends State<PharmacyScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Medicine> get _results {
    final q = _query.trim().toLowerCase();
    return DemoCatalog.medicines
        .where((m) => q.isEmpty || m.name.toLowerCase().contains(q))
        .toList();
  }

  void _addToCart(Medicine m) {
    final cart = context.read<CartProvider>();
    cart.setServiceType('pharmacy', extraFee: cart.extraFee);
    cart.addItem(
      CartItem(
        id: m.id,
        name: m.name,
        price: m.price.toDouble(),
        extraData: {'image': m.image, 'form': m.form},
      ),
    );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('${m.name} · ${'added'.tr()}')));
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final count = context.watch<CartProvider>().items.length;

    return DrScaffold(
      title: 'pharmacy'.tr(),
      padded: false,
      actions: [_CartButton(count: count)],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.screenPadding,
              AppDimens.sm,
              AppDimens.screenPadding,
              AppDimens.lg,
            ),
            child: DrSearchField(
              hint: 'pharmacy_search_hint'.tr(),
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? DrEmptyState(
                    icon: Iconsax.shop,
                    title: 'pharmacy_empty'.tr(),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.screenPadding,
                      0,
                      AppDimens.screenPadding,
                      AppDimens.xxl,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final m = results[i];
                      return DrListRow(
                        title: m.name,
                        subtitle: m.form,
                        imagePath: m.image,
                        meta: formatIqd(m.price),
                        metaIcon: Iconsax.money_3,
                        trailing: _AddButton(onTap: () => _addToCart(m)),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ProductDetailScreen(medicine: m),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusSm + 2),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDimens.radiusSm + 2),
        ),
        child: const Icon(Iconsax.bag_2, size: 17, color: Colors.white),
      ),
    );
  }
}

/// App-bar cart icon with the live line-item count.
class _CartButton extends StatelessWidget {
  const _CartButton({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CartScreen()),
      ),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Icon(
            Iconsax.bag_2,
            size: AppDimens.iconMd,
            color: AppColors.getTextTitle(context),
          ),
          if (count > 0)
            PositionedDirectional(
              top: -4,
              end: -5,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(AppDimens.radiusPill),
                ),
                child: Text(
                  '$count',
                  style: AppTypography.labelSm.copyWith(
                    color: Colors.white,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
