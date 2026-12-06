import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/date_time_helper.dart';
import '../models/trip.dart';
import 'status_badge.dart';

/// Persistent indicator visible across tabs whenever a trip is Running.
class PersistentActiveTripBanner extends StatelessWidget {
  const PersistentActiveTripBanner({
    super.key,
    required this.trip,
    required this.pendingStudentsCount,
    required this.unsynchronisedCount,
    required this.onTapTrip,
    required this.onTapSync,
  });

  final Trip trip;
  final int pendingStudentsCount;
  final int unsynchronisedCount;
  final VoidCallback onTapTrip;
  final VoidCallback onTapSync;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final elapsed = trip.elapsedAt(DateTime.now());

    return Material(
      color: colors.card,
      child: InkWell(
        onTap: onTapTrip,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.border),
            ),
          ),
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.successFg,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  TripDirectionBadge(
                    direction: trip.direction,
                    compact: true,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${trip.busNumber} · ${DateTimeHelper.formatDurationCompact(elapsed)}',
                    style: AppTextStyles.tabularMeta(
                      context,
                      color: colors.heading,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '$pendingStudentsCount pending',
                    style: AppTextStyles.tabularMeta(
                      context,
                      color: pendingStudentsCount > 0
                          ? colors.warningFg
                          : colors.successFg,
                      fontSize: 12,
                    ),
                  ),
                  if (unsynchronisedCount > 0)
                    GestureDetector(
                      onTap: onTapSync,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: colors.warningBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: colors.warningBorder),
                        ),
                        child: Text(
                          '$unsynchronisedCount unsynced',
                          style: AppTextStyles.tabularMeta(
                            context,
                            color: colors.warningFg,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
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
