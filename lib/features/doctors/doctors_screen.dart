// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/data/catalog_models.dart';
import '../../core/data/demo_catalog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/widgets/dr_kit.dart';
import 'doctor_detail_screen.dart';

/// Screen 05 — searchable doctor directory.
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final _search = TextEditingController();
  String _query = '';
  int _tab = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Doctor> get _results {
    final q = _query.trim().toLowerCase();
    final list = DemoCatalog.doctors.where((d) {
      if (q.isEmpty) return true;
      return d.name.toLowerCase().contains(q) ||
          d.speciality.toLowerCase().contains(q) ||
          d.city.toLowerCase().contains(q);
    }).toList();

    // Tab 0 keeps the catalogue order, tab 1 puts the best rated first.
    if (_tab == 1) list.sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;

    return DrScaffold(
      title: 'cat_doctor'.tr(),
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
              hint: 'doctors_search_hint'.tr(),
              controller: _search,
              onChanged: (v) => setState(() => _query = v),
              onFilterTap: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('coming_soon_msg'.tr())),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.screenPadding,
            ),
            child: DrTabs(
              tabs: ['all_specialities'.tr(), 'top_rated'.tr()],
              current: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? DrEmptyState(
                    icon: Iconsax.profile_2user,
                    title: 'doctors_empty'.tr(),
                    message: 'doctors_empty_sub'.tr(),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimens.screenPadding,
                      AppDimens.lg,
                      AppDimens.screenPadding,
                      AppDimens.bottomNavClearance,
                    ),
                    itemCount: results.length,
                    itemBuilder: (context, i) {
                      final d = results[i];
                      return DrListRow(
                        title: d.name,
                        subtitle: d.speciality,
                        imagePath: d.image,
                        rating: d.rating,
                        meta: d.city,
                        circularThumb: true,
                        trailing: Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 14,
                          color: AppColors.getTextMuted(context),
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DoctorDetailScreen(doctor: d),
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
