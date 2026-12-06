import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/attendance_ui_helper.dart';
import '../../core/utils/date_time_helper.dart';
import '../../core/utils/trip_ui_helper.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/undo_snackbar.dart';
import '../../models/route.dart';
import '../../models/trip.dart';
import '../../widgets/bus_info_card.dart';
import '../../widgets/offline_indicator.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/student_card.dart';
import '../../widgets/trip_summary_card.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({
    super.key,
    required this.onOpenStudentsTab,
    required this.onOpenTripHistoryTab,
    required this.onOpenSettingsTab,
    required this.onOpenSyncScreen,
  });

  final VoidCallback onOpenStudentsTab;
  final VoidCallback onOpenTripHistoryTab;
  final VoidCallback onOpenSettingsTab;
  final VoidCallback onOpenSyncScreen;

  @override
  Widget build(BuildContext context) {
    final coordinator = AppScope.of(context);
    final colors = AppColors.of(context);
    final staff = coordinator.authController.currentStaff;
    final bus = coordinator.assignedBus;
    final route = coordinator.assignedRoute;
    final tripController = coordinator.tripController;
    final attendanceController = coordinator.attendanceController;
    final syncController = coordinator.syncController;

    final activeTrip = tripController.activeTrip;
    final isRunning = activeTrip?.isRunning ?? false;
    final summary = attendanceController.summary;
    final lastEvent = attendanceController.lastRecordedEvent;
    final previewStudents = attendanceController.students.take(3).toList();

    return Column(
      children: [
        _DashboardHeader(
          staffName: staff?.name ?? coordinator.conductor.name,
          busNumber: bus.busNumber,
          isOnline: syncController.isOnline,
          unsynchronisedCount: syncController.unsynchronisedCount,
          failedCount: syncController.failedCount,
          isSyncing: syncController.isSyncing,
          onTapSync: onOpenSyncScreen,
          onTapSettings: onOpenSettingsTab,
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BusInfoCard(
                  bus: bus,
                  route: route,
                  driver: coordinator.driver,
                  conductor: coordinator.conductor,
                ),
                const SizedBox(height: AppTheme.cardGap),
                _TripControlCard(
                  activeTrip: activeTrip,
                  isRunning: isRunning,
                  selectedDirectionForNewTrip:
                      tripController.selectedDirectionForNewTrip,
                  routeName: route.name,
                  stopCount: route.stops.length,
                  hasInFlightAttendance:
                      attendanceController.hasInFlightActions,
                  onSelectDirection:
                      tripController.setSelectedDirectionForNewTrip,
                  onStartTrip: () => TripUiHelper.handleStartTrip(context),
                  onEndTrip: () => TripUiHelper.handleEndTrip(context),
                ),
                const SizedBox(height: AppTheme.cardGap),
                TripSummaryCard(
                  summary: summary,
                  onTapViewStudents: onOpenStudentsTab,
                ),
                if (lastEvent != null) ...[
                  const SizedBox(height: AppTheme.cardGap),
                  _LastActionBanner(
                    studentName: lastEvent.studentName,
                    actionLabel: lastEvent.actionType.label,
                    timestamp: lastEvent.timestamp,
                    canUndo: isRunning &&
                        attendanceController.canUndoLastGlobal,
                    onUndo: () async {
                      final res = await attendanceController.undoLastAction(
                        activeTrip: activeTrip,
                      );
                      if (!context.mounted) return;
                      UndoSnackBar.show(context: context, message: res.message);
                    },
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Assigned Students (${attendanceController.students.length})',
                        style: AppTextStyles.headingMedium(context),
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenStudentsTab,
                      child: const Text('Open List'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ...previewStudents.map((student) {
                  final record = attendanceController.recordFor(
                    student.id,
                    tripId: activeTrip?.id,
                  );
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: StudentCard(
                      student: student,
                      record: record,
                      isTripActive: isRunning,
                      isProcessing:
                          attendanceController.isStudentProcessing(student.id),
                      onAction: (action) =>
                          AttendanceUiHelper.performAttendanceAction(
                        context: context,
                        student: student,
                        actionType: action,
                      ),
                      onUndo: record.canUndo
                          ? () => AttendanceUiHelper.undoStudentAction(
                                context: context,
                                student: student,
                              )
                          : null,
                    ),
                  );
                }),
                const SizedBox(height: 4),
                AppPrimaryButton(
                  label: 'View All ${attendanceController.students.length} Students & Record Attendance',
                  icon: Icons.fact_check_rounded,
                  onPressed: onOpenStudentsTab,
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    onPressed: onOpenTripHistoryTab,
                    icon: Icon(
                      Icons.history_rounded,
                      size: 18,
                      color: colors.secondary,
                    ),
                    label: const Text('View Completed Trip History'),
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

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.staffName,
    required this.busNumber,
    required this.isOnline,
    required this.unsynchronisedCount,
    required this.failedCount,
    required this.isSyncing,
    required this.onTapSync,
    required this.onTapSettings,
  });

  final String staffName;
  final String busNumber;
  final bool isOnline;
  final int unsynchronisedCount;
  final int failedCount;
  final bool isSyncing;
  final VoidCallback onTapSync;
  final VoidCallback onTapSettings;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final greeting = DateTimeHelper.greetingForHour(DateTime.now().hour);

    return Container(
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
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$greeting, $busNumber',
                          style: AppTextStyles.headerGreeting(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          staffName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.headerTitle(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OfflineIndicator(
                    isOnline: isOnline,
                    unsynchronisedCount: unsynchronisedCount,
                    failedCount: failedCount,
                    isSyncing: isSyncing,
                    onTap: onTapSync,
                    onDarkHeader: true,
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: colors.primaryLight,
                    borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTapSettings,
                      child: SizedBox(
                        width: AppTheme.minTouchTarget,
                        height: AppTheme.minTouchTarget,
                        child: Icon(
                          Icons.settings_outlined,
                          color: colors.textOnDark,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripControlCard extends StatelessWidget {
  const _TripControlCard({
    required this.activeTrip,
    required this.isRunning,
    required this.selectedDirectionForNewTrip,
    required this.routeName,
    required this.stopCount,
    required this.hasInFlightAttendance,
    required this.onSelectDirection,
    required this.onStartTrip,
    required this.onEndTrip,
  });

  final Trip? activeTrip;
  final bool isRunning;
  final TripDirection selectedDirectionForNewTrip;
  final String routeName;
  final int stopCount;
  final bool hasInFlightAttendance;
  final ValueChanged<TripDirection> onSelectDirection;
  final VoidCallback onStartTrip;
  final VoidCallback onEndTrip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBlue = colors.secondary;
    final displayDirection =
        activeTrip?.direction ?? selectedDirectionForNewTrip;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: colors.border),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Current Trip',
                    style: AppTextStyles.cardTitle(context),
                  ),
                  const SizedBox(width: 8),
                  TripDirectionBadge(
                    direction: displayDirection,
                    fullLabel: true,
                  ),
                ],
              ),
              BusStatusBadge(
                status: activeTrip == null
                    ? BusOperationalStatus.notStarted
                    : activeTrip!.isRunning
                        ? BusOperationalStatus.running
                        : BusOperationalStatus.completed,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isRunning && activeTrip != null) ...[
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _TripDetailStat(
                  label: 'Start Time',
                  value: DateTimeHelper.formatTime(activeTrip!.startTime),
                ),
                _TripDetailStat(
                  label: 'Trip Duration',
                  value: DateTimeHelper.formatDuration(
                    activeTrip!.elapsedAt(DateTime.now()),
                  ),
                ),
                _TripDetailStat(
                  label: 'Assigned Route',
                  value: '$routeName ($stopCount stops)',
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (hasInFlightAttendance)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  'Processing attendance action — End Trip temporarily paused.',
                  style: AppTextStyles.caption(
                    context,
                    color: colors.warningFg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            AppDestructiveButton(
              label: 'End ${activeTrip!.direction.label} Trip',
              icon: Icons.stop_circle_outlined,
              onPressed: hasInFlightAttendance ? null : onEndTrip,
            ),
          ] else ...[
            if (activeTrip != null && activeTrip!.isCompleted) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.infoBg,
                  borderRadius: BorderRadius.circular(AppTheme.innerRadius),
                  border: Border.all(color: colors.infoBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Last ${activeTrip!.direction.label} trip completed at ${DateTimeHelper.formatTime(activeTrip!.endTime)}',
                      style: AppTextStyles.tabularMeta(
                        context,
                        color: colors.infoFg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Attendance is locked for completed trips. Select a direction below to start a new trip.',
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            Text(
              'Select Trip Direction to Start',
              style: AppTextStyles.caption(
                context,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: TripDirection.values.map((dir) {
                final selected = dir == selectedDirectionForNewTrip;
                return ChoiceChip(
                  selected: selected,
                  onSelected: (_) => onSelectDirection(dir),
                  selectedColor: activeBlue,
                  backgroundColor: colors.surfaceSubtle,
                  side: BorderSide(
                    color: selected ? activeBlue : colors.border,
                  ),
                  avatar: Icon(
                    dir == TripDirection.pickup
                        ? Icons.wb_sunny_rounded
                        : Icons.nights_stay_rounded,
                    size: 16,
                    color: selected ? colors.textOnDark : colors.heading,
                  ),
                  label: Text(
                    dir.fullLabel,
                    style: AppTextStyles.labelBadge(
                      context,
                      color: selected ? colors.textOnDark : colors.textPrimary,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            AppPrimaryButton(
              label: 'Start ${selectedDirectionForNewTrip.label} Trip',
              icon: Icons.play_circle_outline_rounded,
              onPressed: onStartTrip,
            ),
          ],
        ],
      ),
    );
  }
}

class _TripDetailStat extends StatelessWidget {
  const _TripDetailStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.caption(context)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.tabularMeta(context, fontSize: 14),
        ),
      ],
    );
  }
}

class _LastActionBanner extends StatelessWidget {
  const _LastActionBanner({
    required this.studentName,
    required this.actionLabel,
    required this.timestamp,
    required this.canUndo,
    required this.onUndo,
  });

  final String studentName;
  final String actionLabel;
  final DateTime timestamp;
  final bool canUndo;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.secondarySoft,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: colors.secondary.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.history_toggle_off_rounded,
              size: 20, color: colors.secondary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Last Action: $studentName · $actionLabel',
                  style: AppTextStyles.tabularMeta(
                    context,
                    color: colors.heading,
                    fontSize: 13,
                  ),
                ),
                Text(
                  'Recorded at ${DateTimeHelper.formatTimeWithSeconds(timestamp)}',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          if (canUndo)
            TextButton.icon(
              onPressed: onUndo,
              icon: const Icon(Icons.undo_rounded, size: 18),
              label: const Text('Undo'),
            ),
        ],
      ),
    );
  }
}
