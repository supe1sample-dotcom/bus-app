import 'package:flutter/material.dart';

import '../../app/app_routes.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/persistent_active_trip_banner.dart';
import '../dashboard/home_dashboard_screen.dart';
import '../settings/settings_screen.dart';
import '../students/student_attendance_screen.dart';
import '../sync/offline_sync_screen.dart';
import '../trip_history/trip_history_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
  }

  void _openSyncScreen() {
    Navigator.of(context).push(
      AppRoutes.buildSmoothRoute(
        builder: (_) => const OfflineSyncScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = AppScope.of(context);
    final tripController = coordinator.tripController;
    final attendanceController = coordinator.attendanceController;
    final syncController = coordinator.syncController;
    final activeTrip = tripController.activeTrip;

    return Scaffold(
      body: Column(
        children: [
          if (activeTrip != null && activeTrip.isRunning)
            PersistentActiveTripBanner(
              trip: activeTrip,
              pendingStudentsCount: attendanceController.summary.pendingCount,
              unsynchronisedCount: syncController.unsynchronisedCount,
              onTapTrip: () => _selectTab(1),
              onTapSync: _openSyncScreen,
            ),
          Expanded(
            child: Stack(
              children: [
                _TabFadeWrapper(
                  isActive: _selectedIndex == 0,
                  child: HomeDashboardScreen(
                    onOpenStudentsTab: () => _selectTab(1),
                    onOpenTripHistoryTab: () => _selectTab(2),
                    onOpenSettingsTab: () => _selectTab(3),
                    onOpenSyncScreen: _openSyncScreen,
                  ),
                ),
                _TabFadeWrapper(
                  isActive: _selectedIndex == 1,
                  child: StudentAttendanceScreen(
                    onOpenSyncScreen: _openSyncScreen,
                  ),
                ),
                _TabFadeWrapper(
                  isActive: _selectedIndex == 2,
                  child: const TripHistoryScreen(),
                ),
                _TabFadeWrapper(
                  isActive: _selectedIndex == 3,
                  child: SettingsScreen(
                    onOpenSyncScreen: _openSyncScreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BusBottomNavBar(
        selectedIndex: _selectedIndex,
        onSelect: _selectTab,
      ),
    );
  }
}

class _TabFadeWrapper extends StatelessWidget {
  const _TabFadeWrapper({
    required this.isActive,
    required this.child,
  });

  final bool isActive;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !isActive,
      child: AnimatedOpacity(
        opacity: isActive ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        child: TickerMode(
          enabled: isActive,
          child: child,
        ),
      ),
    );
  }
}

class _BusBottomNavBar extends StatelessWidget {
  const _BusBottomNavBar({
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  static const _items = [
    (
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Students',
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
    (
      label: 'Trips',
      icon: Icons.history_rounded,
      activeIcon: Icons.history_rounded,
    ),
    (
      label: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(top: BorderSide(color: colors.border)),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 14,
                  offset: const Offset(0, -3),
                ),
              ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppTheme.bottomNavHeight,
          child: Row(
            children: List.generate(_items.length, (index) {
              final item = _items[index];
              final isSelected = selectedIndex == index;
              final activeColor =
                  isDark ? colors.secondaryLight : colors.primary;
              final pillBg =
                  isDark ? colors.secondarySoft : colors.primarySoft;

              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: EdgeInsets.symmetric(
                          horizontal: isSelected ? 14 : 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? pillBg : Colors.transparent,
                          borderRadius:
                              BorderRadius.circular(AppTheme.buttonRadius),
                        ),
                        child: AnimatedScale(
                          scale: isSelected ? 1.08 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          curve: Curves.easeOutBack,
                          child: Icon(
                            isSelected ? item.activeIcon : item.icon,
                            size: 22,
                            color: isSelected
                                ? activeColor
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color:
                              isSelected ? activeColor : colors.textSecondary,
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
