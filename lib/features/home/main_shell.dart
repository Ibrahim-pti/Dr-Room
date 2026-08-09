// intl's TextDirection would otherwise shadow the one from dart:ui.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_typography.dart';
import '../doctors/doctors_screen.dart';
import '../emergency/emergency_screen.dart';
import '../profile/profile_screen.dart';
import 'home_screen.dart';

/// The four-tab frame the app lives in after login.
///
/// [IndexedStack] keeps each tab's scroll position and state alive when the
/// user switches away and back.
class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.onLoggedOut});

  final VoidCallback onLoggedOut;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          const DoctorsScreen(),
          const EmergencyScreen(),
          ProfileScreen(onLoggedOut: widget.onLoggedOut),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        current: _index,
        onChanged: (i) => setState(() => _index = i),
      ),
    );
  }
}

/// Solid primary bar with four destinations. Flat by design — the colour
/// change alone separates it from the content above.
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.current, required this.onChanged});

  final int current;
  final ValueChanged<int> onChanged;

  static const _items = <({IconData icon, String labelKey})>[
    (icon: Iconsax.home_2, labelKey: 'home_tab'),
    (icon: Iconsax.profile_2user, labelKey: 'cat_doctor'),
    (icon: Iconsax.truck_fast, labelKey: 'emergency'),
    (icon: Iconsax.user, labelKey: 'profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primary,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final active = i == current;
              final color = active
                  ? Colors.white
                  : Colors.white.withValues(alpha: 0.62);

              return Expanded(
                child: InkWell(
                  onTap: () => onChanged(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(item.icon, size: AppDimens.iconMd, color: color),
                      const SizedBox(height: AppDimens.xs),
                      Text(
                        item.labelKey.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelSm.copyWith(
                          color: color,
                          fontSize: 10.5,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
