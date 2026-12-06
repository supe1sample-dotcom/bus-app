import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_theme.dart';
import '../models/trip.dart';

class TripSummaryCard extends StatelessWidget {
  const TripSummaryCard({
    super.key,
    required this.summary,
    this.title = 'Attendance Summary',
    this.onTapViewStudents,
  });

  final TripSummarySnapshot summary;
  final String title;
  final VoidCallback? onTapViewStudents;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
              if (onTapViewStudents != null)
                TextButton(
                  onPressed: onTapViewStudents,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text('View Roster'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = constraints.maxWidth < 340
                  ? (constraints.maxWidth - 10) / 2
                  : (constraints.maxWidth - 20) / 3;

              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _MetricTile(
                    width: tileWidth,
                    label: 'Total',
                    value: summary.totalStudents,
                    foreground: colors.heading,
                    background: colors.surfaceSubtle,
                    border: colors.border,
                  ),
                  _MetricTile(
                    width: tileWidth,
                    label: 'Boarded',
                    value: summary.boardedCount,
                    foreground: colors.successFg,
                    background: colors.successBg,
                    border: colors.successBorder,
                  ),
                  _MetricTile(
                    width: tileWidth,
                    label: 'Deboarded',
                    value: summary.deboardedCount,
                    foreground: colors.infoFg,
                    background: colors.infoBg,
                    border: colors.infoBorder,
                  ),
                  _MetricTile(
                    width: tileWidth,
                    label: 'Absent',
                    value: summary.absentCount,
                    foreground: colors.errorFg,
                    background: colors.errorBg,
                    border: colors.errorBorder,
                  ),
                  _MetricTile(
                    width: tileWidth,
                    label: 'Pending',
                    value: summary.pendingCount,
                    foreground: colors.warningFg,
                    background: colors.warningBg,
                    border: colors.warningBorder,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.width,
    required this.label,
    required this.value,
    required this.foreground,
    required this.background,
    required this.border,
  });

  final double width;
  final String label;
  final int value;
  final Color foreground;
  final Color background;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTheme.innerRadius),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$value',
            style: AppTextStyles.metricValue(
              context,
              color: foreground,
            ).copyWith(fontSize: 22),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(
              context,
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
