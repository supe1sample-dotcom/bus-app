import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../models/attendance_record.dart';
import '../../models/student.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/undo_snackbar.dart';

class AttendanceUiHelper {
  const AttendanceUiHelper._();

  static Future<void> performAttendanceAction({
    required BuildContext context,
    required Student student,
    required AttendanceActionType actionType,
  }) async {
    final coordinator = AppScope.of(context);
    final activeTrip = coordinator.tripController.activeTrip;

    if (activeTrip == null || !activeTrip.isRunning) {
      UndoSnackBar.show(
        context: context,
        message: 'Attendance cannot be modified when no trip is active.',
      );
      return;
    }

    if (actionType == AttendanceActionType.absent) {
      final current = coordinator.attendanceController.recordFor(
        student.id,
        tripId: activeTrip.id,
      );
      if (current.status == AttendanceStatus.boarded ||
          current.status == AttendanceStatus.deboarded) {
        UndoSnackBar.show(
          context: context,
          message:
              'Cannot mark Absent while ${student.name} has ${current.status.label} status. Tap Undo first.',
        );
        return;
      }
      if (current.status == AttendanceStatus.absent) {
        UndoSnackBar.show(
          context: context,
          message: '${student.name} is already marked Absent.',
        );
        return;
      }

      final confirmed = await showAppDialog<bool>(
        context: context,
        builder: (_) => AppConfirmationDialog(
          title: 'Mark Student Absent?',
          message:
              'Confirm marking ${student.name} (${student.id}) as Absent for this ${activeTrip.direction.label} trip.',
          confirmLabel: 'Mark Absent',
          icon: Icons.person_off_rounded,
          isDestructive: true,
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }

    final result = await coordinator.attendanceController.recordAction(
      activeTrip: activeTrip,
      student: student,
      actionType: actionType,
    );

    if (!context.mounted) return;

    if (!result.success) {
      UndoSnackBar.show(context: context, message: result.message);
      return;
    }

    UndoSnackBar.show(
      context: context,
      message: result.message,
      onUndo: result.canOfferUndo
          ? () async {
              final undoResult =
                  await coordinator.attendanceController.undoLastAction(
                activeTrip: coordinator.tripController.activeTrip,
                studentId: student.id,
              );
              if (!context.mounted) return;
              UndoSnackBar.show(
                context: context,
                message: undoResult.message,
              );
            }
          : null,
    );
  }

  static Future<void> undoStudentAction({
    required BuildContext context,
    required Student student,
  }) async {
    final coordinator = AppScope.of(context);
    final result = await coordinator.attendanceController.undoLastAction(
      activeTrip: coordinator.tripController.activeTrip,
      studentId: student.id,
    );
    if (!context.mounted) return;
    UndoSnackBar.show(context: context, message: result.message);
  }
}
