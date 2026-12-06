import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_theme.dart';
import '../models/attendance_record.dart';

class AttendanceActionButtons extends StatelessWidget {
  const AttendanceActionButtons({
    super.key,
    required this.currentStatus,
    required this.isTripActive,
    required this.isProcessing,
    required this.canUndo,
    required this.onAction,
    this.onUndo,
  });

  final AttendanceStatus currentStatus;
  final bool isTripActive;
  final bool isProcessing;
  final bool canUndo;
  final ValueChanged<AttendanceActionType> onAction;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final canBoard = isTripActive &&
        !isProcessing &&
        currentStatus == AttendanceStatus.pending;
    final canDeboard = isTripActive &&
        !isProcessing &&
        currentStatus == AttendanceStatus.boarded;
    final canAbsent = isTripActive &&
        !isProcessing &&
        currentStatus == AttendanceStatus.pending;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ActionButtonChip(
              label: 'Boarded',
              icon: Icons.login_rounded,
              isSelected: currentStatus == AttendanceStatus.boarded,
              isEnabled: canBoard,
              isProcessing: isProcessing,
              activeFg: colors.successFg,
              activeBg: colors.successBg,
              activeBorder: colors.successBorder,
              onTap: () => onAction(AttendanceActionType.boarded),
            ),
            _ActionButtonChip(
              label: 'Deboarded',
              icon: Icons.logout_rounded,
              isSelected: currentStatus == AttendanceStatus.deboarded,
              isEnabled: canDeboard,
              isProcessing: isProcessing,
              activeFg: colors.infoFg,
              activeBg: colors.infoBg,
              activeBorder: colors.infoBorder,
              onTap: () => onAction(AttendanceActionType.deboarded),
            ),
            _ActionButtonChip(
              label: 'Absent',
              icon: Icons.cancel_outlined,
              isSelected: currentStatus == AttendanceStatus.absent,
              isEnabled: canAbsent,
              isProcessing: isProcessing,
              activeFg: colors.errorFg,
              activeBg: colors.errorBg,
              activeBorder: colors.errorBorder,
              onTap: () => onAction(AttendanceActionType.absent),
            ),
            if (isTripActive && canUndo && onUndo != null)
              _UndoActionChip(
                isEnabled: !isProcessing,
                onTap: onUndo!,
              ),
          ],
        ),
      ],
    );
  }
}

class _ActionButtonChip extends StatelessWidget {
  const _ActionButtonChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.isEnabled,
    required this.isProcessing,
    required this.activeFg,
    required this.activeBg,
    required this.activeBorder,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final bool isEnabled;
  final bool isProcessing;
  final Color activeFg;
  final Color activeBg;
  final Color activeBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final Color bgColor;
    final Color fgColor;
    final Color borderColor;

    if (isSelected) {
      bgColor = activeBg;
      fgColor = activeFg;
      borderColor = activeBorder;
    } else if (isEnabled) {
      bgColor = colors.surfaceSubtle;
      fgColor = colors.textPrimary;
      borderColor = colors.border;
    } else {
      bgColor = colors.surfaceSubtle.withValues(alpha: 0.55);
      fgColor = colors.textSecondary.withValues(alpha: 0.55);
      borderColor = colors.border.withValues(alpha: 0.65);
    }

    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTheme.minTouchTarget,
            minWidth: 88,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
            border: Border.all(
              color: borderColor,
              width: isSelected ? 1.4 : 1.0,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isProcessing && isSelected)
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                  ),
                )
              else
                Icon(icon, size: 16, color: fgColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.labelBadge(
                    context,
                    color: fgColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UndoActionChip extends StatelessWidget {
  const _UndoActionChip({
    required this.isEnabled,
    required this.onTap,
  });

  final bool isEnabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fg = isEnabled ? colors.secondary : colors.textSecondary;

    return Material(
      color: colors.secondarySoft.withValues(alpha: isEnabled ? 1.0 : 0.45),
      borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppTheme.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
            border: Border.all(
              color: colors.secondary.withValues(alpha: 0.35),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.undo_rounded, size: 16, color: fg),
              const SizedBox(width: 5),
              Text(
                'Undo',
                style: AppTextStyles.labelBadge(context, color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
