// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/data/demo_catalog.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/dr_kit.dart';
import 'lab_detail_screen.dart';

/// Screen 08 — laboratory directory, ordered by distance.
class LabsScreen extends StatefulWidget {
  const LabsScreen({super.key});

  @override
  State<LabsScreen> createState() => _LabsScreenState();
}

class _LabsScreenState extends State<LabsScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Lab> get _results {
    final q = _query.trim().toLowerCase();
    final list = DemoCatalog.labs
        .where((l) =>
            q.isEmpty ||
            l.name.toLowerCase().contains(q) ||
            l.city.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return DrScaffold(
      title: 'cat_lab'.tr(),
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
              hint: 'search_labs'.tr(),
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
                    icon: Iconsax.microscope,
                    title: 'no_labs_found'.tr(),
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
                      final lab = results[i];
                      return DrListRow(
                        title: lab.name,
                        subtitle: lab.city,
                        imagePath: lab.image,
                        rating: lab.rating,
                        meta: '${lab.distanceKm} ${'km_away'.tr()}',
                        metaIcon: Iconsax.location,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => LabDetailScreen(lab: lab),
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
