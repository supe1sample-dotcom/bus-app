import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../models/route.dart';
import '../../models/trip.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../widgets/app_buttons.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/undo_snackbar.dart';
import 'date_time_helper.dart';

class TripUiHelper {
  const TripUiHelper._();

  static Future<void> handleStartTrip(BuildContext context) async {
    final coordinator = AppScope.of(context);
    final tripController = coordinator.tripController;

    if (tripController.hasActiveRunningTrip) {
      UndoSnackBar.show(
        context: context,
        message:
            'A trip is already active on ${coordinator.assignedBus.busNumber}. End it before starting another.',
      );
      return;
    }

    final chosenDirection = await showAppDialog<TripDirection>(
      context: context,
      builder: (_) => StartTripConfirmationDialog(
        bus: coordinator.assignedBus,
        route: coordinator.assignedRoute,
        initialDirection: tripController.selectedDirectionForNewTrip,
      ),
    );

    if (chosenDirection == null || !context.mounted) return;

    final result = await tripController.startTrip(direction: chosenDirection);
    if (!context.mounted) return;
    UndoSnackBar.show(context: context, message: result.message);
  }

  static Future<void> handleEndTrip(BuildContext context) async {
    final coordinator = AppScope.of(context);
    final tripController = coordinator.tripController;
    final attendanceController = coordinator.attendanceController;

    final activeTrip = tripController.activeTrip;
    if (activeTrip == null || !activeTrip.isRunning) {
      UndoSnackBar.show(
        context: context,
        message: 'No active trip to end. Completed trips cannot be reopened.',
      );
      return;
    }

    if (attendanceController.hasInFlightActions) {
      UndoSnackBar.show(
        context: context,
        message:
            'Cannot end trip while attendance actions are being processed. Please wait.',
      );
      return;
    }

    final confirmed = await showAppDialog<bool>(
      context: context,
      builder: (_) => EndTripConfirmationDialog(
        trip: activeTrip,
        summary: attendanceController.summary,
        pendingStudents: attendanceController.pendingStudents,
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final result = await tripController.endTrip();
    if (!context.mounted) return;

    if (!result.success || result.completedTrip == null) {
      UndoSnackBar.show(context: context, message: result.message);
      return;
    }

    await showAppDialog<void>(
      context: context,
      builder: (_) => _TripCompletionSummaryDialog(
        trip: result.completedTrip!,
      ),
    );
  }
}

class _TripCompletionSummaryDialog extends StatelessWidget {
  const _TripCompletionSummaryDialog({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final summary = trip.summary;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: colors.successBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.task_alt_rounded,
                        color: colors.successFg,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${trip.direction.label} Trip Completed',
                        style: AppTextStyles.headingMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '${trip.busNumber} · ${trip.routeName}',
                  style: AppTextStyles.tabularMeta(context),
                ),
                const SizedBox(height: 4),
                Text(
                  'Started ${DateTimeHelper.formatTime(trip.startTime)} · Ended ${DateTimeHelper.formatTime(trip.endTime)}',
                  style: AppTextStyles.caption(context),
                ),
                if (summary != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(AppTheme.innerRadius),
                      border: Border.all(color: colors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RowStat('Total Students', '${summary.totalStudents}'),
                        _RowStat('Boarded', '${summary.boardedCount}'),
                        _RowStat('Deboarded', '${summary.deboardedCount}'),
                        _RowStat('Absent', '${summary.absentCount}'),
                        _RowStat('Pending (Unmarked)', '${summary.pendingCount}'),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Attendance changes are now locked for this completed trip and archived in Trip History.',
                  style: AppTextStyles.caption(context),
                ),
                const SizedBox(height: 18),
                AppPrimaryButton(
                  label: 'Done',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowStat extends StatelessWidget {
  const _RowStat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: AppTextStyles.caption(context)),
          ),
          Text(
            value,
            style: AppTextStyles.tabularMeta(context, fontSize: 13.5),
          ),
        ],
      ),
    );
  }
}
