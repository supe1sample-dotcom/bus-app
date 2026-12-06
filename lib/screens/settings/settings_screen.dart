import 'package:flutter/material.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/animated_pill_switch.dart';
import '../../core/widgets/confirmation_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onOpenSyncScreen,
  });

  final VoidCallback onOpenSyncScreen;

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (_) => const AppConfirmationDialog(
        title: 'Logout?',
        message:
            'Logging out clears your staff session from this device. Unsynchronised attendance records remain safely saved locally.',
        confirmLabel: 'Logout',
        icon: Icons.logout_rounded,
        isDestructive: true,
      ),
    );

    if (confirmed == true && context.mounted) {
      await AppScope.of(context).authController.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = AppScope.of(context);
    final colors = AppColors.of(context);
    final staff = coordinator.authController.currentStaff;
    final settings = coordinator.settingsController;
    final sync = coordinator.syncController;
    final bus = coordinator.assignedBus;
    final driver = coordinator.driver;
    final conductor = coordinator.conductor;
    final route = coordinator.assignedRoute;

    return Column(
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.primary,
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(AppTheme.headerRadius),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Settings',
                    style: AppTextStyles.headerTitle(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Staff profile, assigned bus & app preferences',
                    style: AppTextStyles.headerGreeting(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Staff Profile Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppTheme.cardPadding),
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: colors.border),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.primarySoft,
                        child: Text(
                          staff?.initials ?? 'SV',
                          style: AppTextStyles.headingMedium(
                            context,
                            color: colors.heading,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              staff?.name ?? conductor.name,
                              style: AppTextStyles.cardTitle(context),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${staff?.role ?? 'Bus Conductor'} · ${staff?.employeeCode ?? conductor.badgeNumber}',
                              style: AppTextStyles.caption(context),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              staff?.mobile ?? conductor.phone,
                              style: AppTextStyles.tabularMeta(
                                context,
                                color: colors.textSecondary,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                Text(
                  'Assigned Bus & Crew',
                  style: AppTextStyles.headingMedium(context),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      _DetailListRow(
                        icon: Icons.directions_bus_filled_rounded,
                        title: '${bus.busNumber} · ${bus.registrationNumber}',
                        subtitle: 'Route: ${route.name} (${bus.capacity} seats)',
                      ),
                      Divider(color: colors.divider),
                      _DetailListRow(
                        icon: Icons.person_pin_rounded,
                        title: 'Driver: ${driver.name}',
                        subtitle:
                            '${driver.phone} · Lic: ${driver.licenseNumber}',
                      ),
                      Divider(color: colors.divider),
                      _DetailListRow(
                        icon: Icons.badge_rounded,
                        title: 'Conductor: ${conductor.name}',
                        subtitle:
                            '${conductor.phone} · Badge: ${conductor.badgeNumber}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                Text(
                  'Preferences',
                  style: AppTextStyles.headingMedium(context),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      AnimatedPreferenceSwitchRow(
                        icon: Icons.dark_mode_outlined,
                        title: 'Dark Mode',
                        subtitle: 'Switch between light and dark theme',
                        value: settings.isDarkMode,
                        onChanged: settings.setDarkMode,
                      ),
                      Divider(color: colors.divider),
                      AnimatedPreferenceSwitchRow(
                        icon: Icons.notifications_none_rounded,
                        title: 'Trip Notifications',
                        subtitle: 'Alerts for trip start, end & pending checks',
                        iconBackground: colors.secondarySoft,
                        iconColor: colors.secondary,
                        value: settings.notificationsEnabled,
                        onChanged: settings.setNotificationsEnabled,
                      ),
                      Divider(color: colors.divider),
                      AnimatedPreferenceSwitchRow(
                        icon: Icons.volume_up_outlined,
                        title: 'Sound Feedback',
                        subtitle: 'Audio cue on attendance recording',
                        value: settings.soundEnabled,
                        onChanged: settings.setSoundEnabled,
                      ),
                      Divider(color: colors.divider),
                      AnimatedPreferenceSwitchRow(
                        icon: Icons.vibration_rounded,
                        title: 'Vibration Feedback',
                        subtitle: 'Tactile feedback for attendance actions',
                        value: settings.vibrationEnabled,
                        onChanged: settings.setVibrationEnabled,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.sectionGap),
                Text(
                  'System & Session',
                  style: AppTextStyles.headingMedium(context),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: colors.card,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: onOpenSyncScreen,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 54),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.sync_rounded,
                                  size: 22,
                                  color: colors.secondary,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Offline & Sync Queue',
                                        style: AppTextStyles.bodyLarge(
                                          context,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${sync.unsynchronisedCount} unsynchronised action(s)',
                                        style: AppTextStyles.caption(context),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: colors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Divider(color: colors.divider),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              size: 22,
                              color: colors.heading,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'App Version',
                                style: AppTextStyles.bodyLarge(
                                  context,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              AppConfig.appVersion,
                              style: AppTextStyles.tabularMeta(
                                context,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(color: colors.divider),
                      InkWell(
                        onTap: () => _confirmLogout(context),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 54),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.logout_rounded,
                                  size: 22,
                                  color: colors.errorFg,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'Logout',
                                    style: AppTextStyles.bodyLarge(
                                      context,
                                      color: colors.errorFg,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 20,
                                  color: colors.errorFg,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailListRow extends StatelessWidget {
  const _DetailListRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: colors.heading),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyLarge(
                    context,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
