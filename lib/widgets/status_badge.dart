import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_theme.dart';
import '../models/attendance_record.dart';
import '../models/bus.dart';
import '../models/pending_sync_action.dart';
import '../models/route.dart';

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
    required this.border,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;
  final Color border;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 13 : 15, color: foreground),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelBadge(
                context,
                color: foreground,
                compact: compact,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Exact Parent App blue pill for Pickup / Drop trip direction indicators.
class TripDirectionBadge extends StatelessWidget {
  const TripDirectionBadge({
    super.key,
    required this.direction,
    this.compact = false,
    this.fullLabel = false,
  });

  final TripDirection direction;
  final bool compact;
  final bool fullLabel;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final blueFill = colors.secondary;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: blueFill,
        borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            direction == TripDirection.pickup
                ? Icons.wb_sunny_rounded
                : Icons.nights_stay_rounded,
            size: compact ? 13 : 14,
            color: colors.textOnDark,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              fullLabel ? direction.fullLabel : direction.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelBadge(
                context,
                color: colors.textOnDark,
                compact: compact,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BusStatusBadge extends StatelessWidget {
  const BusStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final BusOperationalStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (icon, fg, bg, border) = switch (status) {
      BusOperationalStatus.running => (
          Icons.directions_bus_rounded,
          colors.successFg,
          colors.successBg,
          colors.successBorder,
        ),
      BusOperationalStatus.completed => (
          Icons.task_alt_rounded,
          colors.infoFg,
          colors.infoBg,
          colors.infoBorder,
        ),
      BusOperationalStatus.notStarted => (
          Icons.pause_circle_outline_rounded,
          colors.neutralFg,
          colors.neutralBg,
          colors.neutralBorder,
        ),
    };

    return _BadgePill(
      icon: icon,
      label: status.label,
      foreground: fg,
      background: bg,
      border: border,
      compact: compact,
    );
  }
}

class AttendanceStatusBadge extends StatelessWidget {
  const AttendanceStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final AttendanceStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (icon, fg, bg, border) = switch (status) {
      AttendanceStatus.boarded => (
          Icons.check_circle_rounded,
          colors.successFg,
          colors.successBg,
          colors.successBorder,
        ),
      AttendanceStatus.deboarded => (
          Icons.home_rounded,
          colors.infoFg,
          colors.infoBg,
          colors.infoBorder,
        ),
      AttendanceStatus.absent => (
          Icons.cancel_rounded,
          colors.errorFg,
          colors.errorBg,
          colors.errorBorder,
        ),
      AttendanceStatus.pending => (
          Icons.schedule_rounded,
          colors.warningFg,
          colors.warningBg,
          colors.warningBorder,
        ),
    };

    return _BadgePill(
      icon: icon,
      label: status.label,
      foreground: fg,
      background: bg,
      border: border,
      compact: compact,
    );
  }
}

class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({
    super.key,
    required this.status,
    this.compact = true,
  });

  final SyncItemStatus status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final (icon, fg, bg, border) = switch (status) {
      SyncItemStatus.queued => (
          Icons.cloud_upload_outlined,
          colors.warningFg,
          colors.warningBg,
          colors.warningBorder,
        ),
      SyncItemStatus.syncing => (
          Icons.sync_rounded,
          colors.infoFg,
          colors.infoBg,
          colors.infoBorder,
        ),
      SyncItemStatus.failed => (
          Icons.error_outline_rounded,
          colors.errorFg,
          colors.errorBg,
          colors.errorBorder,
        ),
      SyncItemStatus.synced => (
          Icons.cloud_done_rounded,
          colors.successFg,
          colors.successBg,
          colors.successBorder,
        ),
    };

    return _BadgePill(
      icon: icon,
      label: status.label,
      foreground: fg,
      background: bg,
      border: border,
      compact: compact,
    );
  }
}
