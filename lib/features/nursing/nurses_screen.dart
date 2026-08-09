// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/data/demo_catalog.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/dr_kit.dart';
import 'nurse_detail_screen.dart';

/// Screen 11 — nurses available for home visits.
class NursesScreen extends StatefulWidget {
  const NursesScreen({super.key});

  @override
  State<NursesScreen> createState() => _NursesScreenState();
}

class _NursesScreenState extends State<NursesScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Nurse> get _results {
    final q = _query.trim().toLowerCase();
    return DemoCatalog.nurses
        .where((n) =>
            q.isEmpty ||
            n.name.toLowerCase().contains(q) ||
            n.city.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return DrScaffold(
      title: 'cat_nursing'.tr(),
      padded: false,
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
              hint: 'nurses_search_hint'.tr(),
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              onFilterTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('coming_soon_msg'.tr())),
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? DrEmptyState(
                    icon: Iconsax.health,
                    title: 'nurses_empty'.tr(),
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
                      final n = results[i];
                      return DrListRow(
                        title: n.name,
                        subtitle:
                            '${n.yearsExperience} ${'years_experience'.tr()}',
                        imagePath: n.image,
                        rating: n.rating,
                        meta: n.city,
                        circularThumb: true,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => NurseDetailScreen(nurse: n),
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
