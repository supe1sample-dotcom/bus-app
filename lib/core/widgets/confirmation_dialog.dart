import 'package:flutter/material.dart';

import '../../models/bus.dart';
import '../../models/route.dart';
import '../../models/student.dart';
import '../../models/trip.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'app_buttons.dart';

/// Displays an animated centered dialog matching Parent App's 220ms fade+scale.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.46),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, animation, secondaryAnimation) => builder(context),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class AppConfirmationDialog extends StatelessWidget {
  const AppConfirmationDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    this.cancelLabel = 'Cancel',
    this.icon = Icons.help_outline_rounded,
    this.isDestructive = false,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final String cancelLabel;
  final IconData icon;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final iconColor = isDestructive ? colors.errorFg : colors.secondary;
    final iconBg = isDestructive ? colors.errorBg : colors.secondarySoft;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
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
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: iconColor, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: AppTextStyles.headingMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  message,
                  style: AppTextStyles.bodyMedium(context),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: cancelLabel,
                        onPressed: () => Navigator.of(context).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: isDestructive
                          ? AppDestructiveButton(
                              label: confirmLabel,
                              onPressed: () => Navigator.of(context).pop(true),
                            )
                          : AppPrimaryButton(
                              label: confirmLabel,
                              onPressed: () => Navigator.of(context).pop(true),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StartTripConfirmationDialog extends StatefulWidget {
  const StartTripConfirmationDialog({
    super.key,
    required this.bus,
    required this.route,
    required this.initialDirection,
  });

  final Bus bus;
  final BusRoute route;
  final TripDirection initialDirection;

  @override
  State<StartTripConfirmationDialog> createState() =>
      _StartTripConfirmationDialogState();
}

class _StartTripConfirmationDialogState
    extends State<StartTripConfirmationDialog> {
  late TripDirection _direction;

  @override
  void initState() {
    super.initState();
    _direction = widget.initialDirection;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeBlue = isDark ? colors.secondary : colors.secondary;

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
                        color: colors.secondarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.directions_bus_rounded,
                        color: activeBlue,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Start New Trip',
                        style: AppTextStyles.headingMedium(context),
                      ),
                    ),
                  ],
                ),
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
                      Text(
                        'Assigned Bus: ${widget.bus.busNumber} (${widget.bus.registrationNumber})',
                        style: AppTextStyles.tabularMeta(context),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Route: ${widget.route.name}',
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Select Trip Direction',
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
                    final selected = dir == _direction;
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) => setState(() => _direction = dir),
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
                          color:
                              selected ? colors.textOnDark : colors.textPrimary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                Text(
                  'Confirming will capture the current local start time and reset student attendance for this trip.',
                  style: AppTextStyles.bodyMuted(context),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: AppSecondaryButton(
                        label: 'Cancel',
                        onPressed: () => Navigator.of(context).pop(null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'Start ${_direction.label}',
                        onPressed: () => Navigator.of(context).pop(_direction),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EndTripConfirmationDialog extends StatelessWidget {
  const EndTripConfirmationDialog({
    super.key,
    required this.trip,
    required this.summary,
    required this.pendingStudents,
  });

  final Trip trip;
  final TripSummarySnapshot summary;
  final List<Student> pendingStudents;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.dialogRadius),
        side: BorderSide(color: colors.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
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
                      color: colors.warningBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.flag_rounded,
                      color: colors.warningFg,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'End ${trip.direction.label} Trip?',
                      style: AppTextStyles.headingMedium(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Ending this trip captures the current time, marks ${trip.busNumber} Completed, and locks further attendance edits.',
                style: AppTextStyles.bodyMuted(context),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(AppTheme.innerRadius),
                  border: Border.all(color: colors.border),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _SummaryChip(
                      label: 'Total: ${summary.totalStudents}',
                      color: colors.heading,
                    ),
                    _SummaryChip(
                      label: 'Boarded: ${summary.boardedCount}',
                      color: colors.successFg,
                    ),
                    _SummaryChip(
                      label: 'Deboarded: ${summary.deboardedCount}',
                      color: colors.infoFg,
                    ),
                    _SummaryChip(
                      label: 'Absent: ${summary.absentCount}',
                      color: colors.errorFg,
                    ),
                    _SummaryChip(
                      label: 'Pending: ${summary.pendingCount}',
                      color: colors.warningFg,
                    ),
                  ],
                ),
              ),
              if (pendingStudents.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.warningBg,
                    borderRadius: BorderRadius.circular(AppTheme.innerRadius),
                    border: Border.all(color: colors.warningBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 18,
                            color: colors.warningFg,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${pendingStudents.length} student(s) still Pending',
                              style: AppTextStyles.caption(
                                context,
                                color: colors.warningFg,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Pending students will remain Pending and will NOT be marked Absent automatically.',
                        style: AppTextStyles.caption(
                          context,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 140),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: pendingStudents.length,
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: colors.divider,
                      ),
                      itemBuilder: (context, index) {
                        final student = pendingStudents[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${student.name} (${student.id})',
                                  style: AppTextStyles.tabularMeta(
                                    context,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                student.stopName,
                                style: AppTextStyles.caption(context),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'Keep Running',
                      onPressed: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppDestructiveButton(
                      label: 'Confirm End',
                      onPressed: () => Navigator.of(context).pop(true),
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

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: AppTextStyles.tabularMeta(
        context,
        color: color,
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
