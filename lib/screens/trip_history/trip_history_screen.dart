import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_helper.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../core/widgets/press_scale_card.dart';
import '../../models/route.dart';
import '../../models/trip.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/trip_summary_card.dart';

class TripHistoryScreen extends StatelessWidget {
  const TripHistoryScreen({super.key});

  void _openTripDetail(BuildContext context, Trip trip) {
    final colors = AppColors.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.headerRadius),
        ),
      ),
      builder: (_) => _TripDetailBottomSheet(trip: trip),
    );
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = AppScope.of(context);
    final tripController = coordinator.tripController;
    final colors = AppColors.of(context);
    final history = tripController.filteredTripHistory;
    final activeFilter = tripController.historyDirectionFilter;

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
                    'Trip History',
                    style: AppTextStyles.headerTitle(context),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Completed ${coordinator.assignedBus.busNumber} Pickup & Drop logs',
                    style: AppTextStyles.headerGreeting(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _DirectionFilterChip(
                      label: 'All Trips',
                      selected: activeFilter == null,
                      onSelected: () =>
                          tripController.setHistoryDirectionFilter(null),
                    ),
                    _DirectionFilterChip(
                      label: 'Pickup',
                      selected: activeFilter == TripDirection.pickup,
                      onSelected: () => tripController
                          .setHistoryDirectionFilter(TripDirection.pickup),
                    ),
                    _DirectionFilterChip(
                      label: 'Drop',
                      selected: activeFilter == TripDirection.drop,
                      onSelected: () => tripController
                          .setHistoryDirectionFilter(TripDirection.drop),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (history.isEmpty)
                  const AppStateCard(
                    icon: Icons.history_toggle_off_rounded,
                    title: 'No Completed Trips',
                    description:
                        'Completed trips for this filter will appear here once ended.',
                  )
                else
                  ...history.map(
                    (trip) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _TripHistoryCard(
                        trip: trip,
                        onTap: () => _openTripDetail(context, trip),
                      ),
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

class _DirectionFilterChip extends StatelessWidget {
  const _DirectionFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: colors.secondary,
      backgroundColor: colors.surfaceSubtle,
      side: BorderSide(color: selected ? colors.secondary : colors.border),
      label: Text(
        label,
        style: AppTextStyles.labelBadge(
          context,
          color: selected ? colors.textOnDark : colors.textPrimary,
        ),
      ),
    );
  }
}

class _TripHistoryCard extends StatelessWidget {
  const _TripHistoryCard({
    required this.trip,
    required this.onTap,
  });

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final summary = trip.summary;
    final duration = trip.elapsedAt(trip.endTime ?? DateTime.now());

    return PressScaleCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    DateTimeHelper.formatDate(trip.tripDate),
                    style: AppTextStyles.cardTitle(context),
                  ),
                  const SizedBox(width: 8),
                  TripDirectionBadge(
                    direction: trip.direction,
                    compact: true,
                  ),
                ],
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.textSecondary,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${trip.busNumber} · ${trip.routeName}',
            style: AppTextStyles.tabularMeta(
              context,
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${DateTimeHelper.formatTime(trip.startTime)} - ${DateTimeHelper.formatTime(trip.endTime)} (${DateTimeHelper.formatDurationCompact(duration)})',
            style: AppTextStyles.tabularMeta(
              context,
              color: colors.heading,
              fontSize: 13,
            ),
          ),
          if (summary != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Divider(color: colors.divider),
            ),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              children: [
                _MiniStat('Total', summary.totalStudents, colors.heading),
                _MiniStat('Boarded', summary.boardedCount, colors.successFg),
                _MiniStat('Deboarded', summary.deboardedCount, colors.infoFg),
                _MiniStat('Absent', summary.absentCount, colors.errorFg),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(this.label, this.value, this.color);

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: AppTextStyles.tabularMeta(
        context,
        color: color,
        fontSize: 12.5,
      ),
    );
  }
}

class _TripDetailBottomSheet extends StatelessWidget {
  const _TripDetailBottomSheet({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final duration = trip.elapsedAt(trip.endTime ?? DateTime.now());

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    DateTimeHelper.formatDate(trip.tripDate),
                    style: AppTextStyles.headingMedium(context),
                  ),
                  TripDirectionBadge(
                    direction: trip.direction,
                    fullLabel: true,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${trip.busNumber} · ${trip.routeName}',
                style: AppTextStyles.tabularMeta(
                  context,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Start: ${DateTimeHelper.formatTime(trip.startTime)} · End: ${DateTimeHelper.formatTime(trip.endTime)} · Duration: ${DateTimeHelper.formatDurationCompact(duration)}',
                style: AppTextStyles.caption(context),
              ),
              const SizedBox(height: 16),
              if (trip.summary != null)
                TripSummaryCard(
                  title: 'Trip Attendance Summary',
                  summary: trip.summary!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
