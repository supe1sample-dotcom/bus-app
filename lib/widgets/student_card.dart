import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/date_time_helper.dart';
import '../models/attendance_record.dart';
import '../models/student.dart';
import 'attendance_action_buttons.dart';
import 'status_badge.dart';

class StudentCard extends StatelessWidget {
  const StudentCard({
    super.key,
    required this.student,
    required this.record,
    required this.isTripActive,
    required this.isProcessing,
    required this.onAction,
    this.onUndo,
    this.compactPreview = false,
  });

  final Student student;
  final AttendanceRecord record;
  final bool isTripActive;
  final bool isProcessing;
  final ValueChanged<AttendanceActionType> onAction;
  final VoidCallback? onUndo;
  final bool compactPreview;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final lastActionText = record.lastActionType != null &&
            record.lastActionTimestamp != null
        ? 'Last: ${record.lastActionType!.label} at ${DateTimeHelper.formatTime(record.lastActionTimestamp)}'
        : 'No attendance action recorded yet';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: isProcessing
              ? colors.secondary.withValues(alpha: 0.6)
              : colors.border,
        ),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: colors.primarySoft,
                child: Text(
                  student.initials,
                  style: AppTextStyles.tabularMeta(
                    context,
                    color: colors.heading,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: AppTextStyles.cardTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${student.id} · ${student.classSectionLabel}',
                      style: AppTextStyles.tabularMeta(
                        context,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Stop: ${student.stopName}',
                      style: AppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AttendanceStatusBadge(
                status: record.status,
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: colors.surfaceSubtle,
              borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: colors.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    lastActionText,
                    style: AppTextStyles.tabularMeta(
                      context,
                      color: colors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (isProcessing)
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        colors.secondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (!compactPreview) ...[
            const SizedBox(height: 12),
            AttendanceActionButtons(
              currentStatus: record.status,
              isTripActive: isTripActive,
              isProcessing: isProcessing,
              canUndo: record.canUndo,
              onAction: onAction,
              onUndo: onUndo,
            ),
          ],
        ],
      ),
    );
  }
}
