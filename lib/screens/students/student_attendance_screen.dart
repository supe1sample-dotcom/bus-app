import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../controllers/attendance_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/attendance_ui_helper.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../core/widgets/undo_snackbar.dart';
import '../../models/route.dart';
import '../../widgets/offline_indicator.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/student_card.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({
    super.key,
    required this.onOpenSyncScreen,
  });

  final VoidCallback onOpenSyncScreen;

  @override
  State<StudentAttendanceScreen> createState() =>
      _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _collapsedStopIds = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleStopCollapsed(String stopId) {
    setState(() {
      if (_collapsedStopIds.contains(stopId)) {
        _collapsedStopIds.remove(stopId);
      } else {
        _collapsedStopIds.add(stopId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = AppScope.of(context);
    final colors = AppColors.of(context);
    final tripController = coordinator.tripController;
    final attendanceController = coordinator.attendanceController;
    final syncController = coordinator.syncController;

    final activeTrip = tripController.activeTrip;
    final isTripActive = activeTrip?.isRunning ?? false;
    final direction = activeTrip?.direction ??
        tripController.selectedDirectionForNewTrip;
    final summary = attendanceController.summary;
    final groups = attendanceController.groupedStudents(direction: direction);

    if (_searchController.text != attendanceController.searchQuery) {
      _searchController.value = TextEditingValue(
        text: attendanceController.searchQuery,
        selection: TextSelection.collapsed(
          offset: attendanceController.searchQuery.length,
        ),
      );
    }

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
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Student Attendance',
                                style: AppTextStyles.headerTitle(context),
                              ),
                            ),
                            const SizedBox(width: 8),
                            TripDirectionBadge(
                              direction: direction,
                              compact: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${coordinator.assignedBus.busNumber} · ${summary.pendingCount} pending of ${summary.totalStudents}',
                          style: AppTextStyles.headerGreeting(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  OfflineIndicator(
                    isOnline: syncController.isOnline,
                    unsynchronisedCount: syncController.unsynchronisedCount,
                    failedCount: syncController.failedCount,
                    isSyncing: syncController.isSyncing,
                    onTap: widget.onOpenSyncScreen,
                    onDarkHeader: true,
                  ),
                ],
              ),
            ),
          ),
        ),
        // Pinned compact search + status filter strip for minimal scrolling
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          decoration: BoxDecoration(
            color: colors.card,
            border: Border(bottom: BorderSide(color: colors.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppSearchField(
                      controller: _searchController,
                      hintText: 'Search by student name or ID...',
                      onChanged: attendanceController.setSearchQuery,
                    ),
                  ),
                  if (isTripActive && attendanceController.canUndoLastGlobal)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Material(
                        color: colors.secondarySoft,
                        borderRadius:
                            BorderRadius.circular(AppTheme.innerRadius),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () async {
                            final res =
                                await attendanceController.undoLastAction(
                              activeTrip: activeTrip,
                            );
                            if (!context.mounted) return;
                            UndoSnackBar.show(
                              context: context,
                              message: res.message,
                            );
                          },
                          child: Container(
                            constraints: const BoxConstraints(
                              minHeight: AppTheme.minTouchTarget,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppTheme.innerRadius,
                              ),
                              border: Border.all(
                                color: colors.secondary.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.undo_rounded,
                                  size: 18,
                                  color: colors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Undo',
                                  style: AppTextStyles.labelBadge(
                                    context,
                                    color: colors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: AttendanceFilterOption.values.map((option) {
                    final count = switch (option) {
                      AttendanceFilterOption.all => summary.totalStudents,
                      AttendanceFilterOption.pending => summary.pendingCount,
                      AttendanceFilterOption.boarded => summary.boardedCount,
                      AttendanceFilterOption.deboarded =>
                        summary.deboardedCount,
                      AttendanceFilterOption.absent => summary.absentCount,
                    };
                    final selected = attendanceController.filter == option;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        selected: selected,
                        onSelected: (_) =>
                            attendanceController.setFilter(option),
                        selectedColor: colors.secondary,
                        backgroundColor: colors.surfaceSubtle,
                        side: BorderSide(
                          color: selected ? colors.secondary : colors.border,
                        ),
                        label: Text(
                          '${option.label} ($count)',
                          style: AppTextStyles.labelBadge(
                            context,
                            color: selected
                                ? colors.textOnDark
                                : colors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (!isTripActive) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.warningBg,
                    borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
                    border: Border.all(color: colors.warningBorder),
                  ),
                  child: Text(
                    activeTrip != null && activeTrip.isCompleted
                        ? 'Trip completed — attendance changes are locked.'
                        : 'Start a trip on Home to enable attendance recording.',
                    style: AppTextStyles.caption(
                      context,
                      color: colors.warningFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: groups.isEmpty
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: AppStateCard(
                    icon: Icons.search_off_rounded,
                    title: 'No Matching Students',
                    description:
                        'No students match your current search or filter selection.',
                    actionLabel: 'Clear Filters',
                    onAction: () {
                      _searchController.clear();
                      attendanceController.setSearchQuery('');
                      attendanceController.setFilter(AttendanceFilterOption.all);
                    },
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                  itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    final isCollapsed =
                        _collapsedStopIds.contains(group.stop.id);
                    final scheduledTime = direction == TripDirection.pickup
                        ? group.stop.pickupScheduledTime
                        : group.stop.dropScheduledTime;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _StopGroupHeader(
                            group: group,
                            scheduledTime: scheduledTime,
                            isCollapsed: isCollapsed,
                            onTap: () => _toggleStopCollapsed(group.stop.id),
                          ),
                          if (!isCollapsed) ...[
                            const SizedBox(height: 10),
                            ...group.visibleStudents.map((student) {
                              final record = attendanceController.recordFor(
                                student.id,
                                tripId: activeTrip?.id,
                              );
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: StudentCard(
                                  student: student,
                                  record: record,
                                  isTripActive: isTripActive,
                                  isProcessing: attendanceController
                                      .isStudentProcessing(student.id),
                                  onAction: (action) => AttendanceUiHelper
                                      .performAttendanceAction(
                                    context: context,
                                    student: student,
                                    actionType: action,
                                  ),
                                  onUndo: record.canUndo
                                      ? () =>
                                          AttendanceUiHelper.undoStudentAction(
                                            context: context,
                                            student: student,
                                          )
                                      : null,
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _StopGroupHeader extends StatelessWidget {
  const _StopGroupHeader({
    required this.group,
    required this.scheduledTime,
    required this.isCollapsed,
    required this.onTap,
  });

  final StopAttendanceGroup group;
  final String scheduledTime;
  final bool isCollapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Material(
      color: colors.surfaceSubtle,
      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${group.stop.order}',
                  style: AppTextStyles.tabularMeta(
                    context,
                    color: colors.textOnDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.stop.name,
                      style: AppTextStyles.cardTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$scheduledTime · ${group.stop.landmark}',
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.card,
                  borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
                  border: Border.all(color: colors.border),
                ),
                child: Text(
                  '${group.totalAtStop} (${group.pendingAtStop} pend)',
                  style: AppTextStyles.tabularMeta(
                    context,
                    color: group.pendingAtStop > 0
                        ? colors.warningFg
                        : colors.successFg,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                isCollapsed
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.keyboard_arrow_up_rounded,
                color: colors.heading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
