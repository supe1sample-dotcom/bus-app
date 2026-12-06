import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_theme.dart';
import '../models/bus.dart';
import '../models/conductor.dart';
import '../models/driver.dart';
import '../models/route.dart';
import 'status_badge.dart';

class BusInfoCard extends StatelessWidget {
  const BusInfoCard({
    super.key,
    required this.bus,
    required this.route,
    required this.driver,
    required this.conductor,
  });

  final Bus bus;
  final BusRoute route;
  final Driver driver;
  final Conductor conductor;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: colors.border),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: colors.shadow,
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.directions_bus_filled_rounded,
                  color: colors.heading,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bus.busNumber,
                      style: AppTextStyles.cardTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bus.registrationNumber,
                      style: AppTextStyles.tabularMeta(
                        context,
                        color: colors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              BusStatusBadge(status: bus.status, compact: true),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: colors.divider),
          ),
          _InfoDetailRow(
            icon: Icons.route_rounded,
            label: 'Assigned Route',
            value: '${route.name} (${route.stops.length} stops)',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 16,
            runSpacing: 10,
            children: [
              _StaffCell(
                role: 'Driver',
                name: driver.name,
              ),
              _StaffCell(
                role: 'Conductor',
                name: conductor.name,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoDetailRow extends StatelessWidget {
  const _InfoDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: colors.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyles.caption(context)),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.tabularMeta(context, fontSize: 13.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StaffCell extends StatelessWidget {
  const _StaffCell({required this.role, required this.name});

  final String role;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(role, style: AppTextStyles.caption(context)),
        const SizedBox(height: 2),
        Text(
          name,
          style: AppTextStyles.tabularMeta(context, fontSize: 13.5),
        ),
      ],
    );
  }
}
