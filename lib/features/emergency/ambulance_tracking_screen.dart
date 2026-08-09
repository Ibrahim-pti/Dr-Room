import 'dart:async';

// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/dr_kit.dart';

/// Screen 17 — live route of the dispatched ambulance with its ETA.
class AmbulanceTrackingScreen extends StatefulWidget {
  const AmbulanceTrackingScreen({super.key});

  @override
  State<AmbulanceTrackingScreen> createState() =>
      _AmbulanceTrackingScreenState();
}

class _AmbulanceTrackingScreenState extends State<AmbulanceTrackingScreen> {
  /// Patient pickup point. Replace with the device location once the
  /// permission flow is wired up.
  static const _destination = LatLng(36.1911, 43.9930);

  /// Where the ambulance starts from, and the road it follows in.
  static const _route = <LatLng>[
    LatLng(36.2050, 44.0180),
    LatLng(36.2005, 44.0102),
    LatLng(36.1968, 44.0035),
    LatLng(36.1934, 43.9975),
    _destination,
  ];

  Timer? _timer;
  int _leg = 0;
  int _minutesAway = 7;

  LatLng get _ambulance => _route[_leg];

  @override
  void initState() {
    super.initState();
    // Advances the marker along the route so the screen is visibly live.
    _timer = Timer.periodic(const Duration(seconds: 3), (t) {
      if (!mounted) return;
      if (_leg >= _route.length - 1) {
        t.cancel();
        return;
      }
      setState(() {
        _leg++;
        if (_minutesAway > 1) _minutesAway -= 2;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _arrived => _leg >= _route.length - 1;

  @override
  Widget build(BuildContext context) {
    return DrScaffold(
      title: 'call_ambulance'.tr(),
      padded: false,
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(36.1980, 44.0055),
                initialZoom: 13.6,
                interactionOptions: InteractionOptions(
                  flags: InteractiveFlag.pinchZoom | InteractiveFlag.drag,
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.drroom.app',
                ),
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: _route,
                      strokeWidth: 4,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _destination,
                      width: 40,
                      height: 40,
                      child: const _MapPin(
                        icon: Iconsax.location,
                        color: AppColors.primary,
                      ),
                    ),
                    Marker(
                      point: _ambulance,
                      width: 40,
                      height: 40,
                      child: const _MapPin(
                        icon: Iconsax.truck_fast,
                        color: AppColors.emergency,
                      ),
                    ),
                  ],
                ),
                // OpenStreetMap's licence requires visible attribution.
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppDimens.screenPadding),
            child: DrCard(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color:
                              AppColors.emergency.withValues(alpha: 0.10),
                          borderRadius:
                              BorderRadius.circular(AppDimens.radiusMd),
                        ),
                        child: const Icon(
                          Iconsax.truck_fast,
                          color: AppColors.emergency,
                          size: AppDimens.iconMd,
                        ),
                      ),
                      const SizedBox(width: AppDimens.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _arrived
                                  ? 'ambulance_arrived'.tr()
                                  : 'ambulance_on_way'.tr(),
                              style: AppTypography.labelMd.copyWith(
                                color: AppColors.getTextTitle(context),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _arrived
                                  ? 'ambulance_arrived_sub'.tr()
                                  : '${'ambulance_eta'.tr()} '
                                      '$_minutesAway ${'minutes'.tr()}',
                              style: AppTypography.bodySm.copyWith(
                                color: AppColors.getTextSubtitle(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.lg),
                  DrOutlineButton(
                    label: 'call'.tr(),
                    icon: Iconsax.call,
                    onPressed: () =>
                        ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('coming_soon_msg'.tr())),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2.5),
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}
