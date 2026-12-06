import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_time_helper.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../core/widgets/undo_snackbar.dart';
import '../../models/pending_sync_action.dart';
import '../../widgets/status_badge.dart';

class OfflineSyncScreen extends StatelessWidget {
  const OfflineSyncScreen({super.key});

  Future<void> _handleSyncAll(BuildContext context) async {
    final syncController = AppScope.of(context).syncController;
    final result = await syncController.syncAllPending();
    if (!context.mounted) return;
    UndoSnackBar.show(context: context, message: result.message);
  }

  Future<void> _handleRetrySingle(
    BuildContext context,
    PendingSyncAction item,
  ) async {
    final syncController = AppScope.of(context).syncController;
    final result = await syncController.retrySingleAction(item.id);
    if (!context.mounted) return;
    UndoSnackBar.show(context: context, message: result.message);
  }

  @override
  Widget build(BuildContext context) {
    final coordinator = AppScope.of(context);
    final syncController = coordinator.syncController;
    final colors = AppColors.of(context);

    final queue = syncController.unsynchronisedItems;
    final isOnline = syncController.isOnline;
    final isSyncing = syncController.isSyncing;
    final failedCount = syncController.failedCount;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Offline & Sync Queue'),
            Text(
              '${coordinator.assignedBus.busNumber} · Local Queue Persistence',
              style: AppTextStyles.caption(
                context,
                color: colors.textOnDarkMuted,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Simulated Sync Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colors.secondarySoft,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(
                    color: colors.secondary.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 20,
                      color: colors.secondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Phase 1 Simulated Synchronisation',
                            style: AppTextStyles.cardTitle(
                              context,
                              color: colors.heading,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Attendance actions are saved locally on this device across app restarts. Sync Now simulates sequential server delivery without contacting a backend.',
                            style: AppTextStyles.caption(
                              context,
                              color: colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.cardGap),
              // Summary Status Card
              Container(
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
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: isOnline
                                    ? colors.successFg
                                    : colors.warningFg,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isOnline ? 'Connection: Online' : 'Connection: Offline',
                              style: AppTextStyles.cardTitle(context),
                            ),
                          ],
                        ),
                        if (isSyncing)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.infoBg,
                              borderRadius: BorderRadius.circular(
                                AppTheme.badgeRadius,
                              ),
                              border: Border.all(color: colors.infoBorder),
                            ),
                            child: Text(
                              'Syncing...',
                              style: AppTextStyles.labelBadge(
                                context,
                                color: colors.infoFg,
                                compact: true,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 18,
                      runSpacing: 12,
                      children: [
                        _SyncMetric(
                          label: 'Unsynchronised Actions',
                          value: '${queue.length}',
                          color: queue.isNotEmpty
                              ? colors.warningFg
                              : colors.successFg,
                        ),
                        _SyncMetric(
                          label: 'Failed Items',
                          value: '$failedCount',
                          color: failedCount > 0
                              ? colors.errorFg
                              : colors.textSecondary,
                        ),
                        _SyncMetric(
                          label: 'Last Successful Sync',
                          value: syncController.lastSyncedAt != null
                              ? DateTimeHelper.formatTime(
                                  syncController.lastSyncedAt,
                                )
                              : 'Never',
                          color: colors.heading,
                        ),
                      ],
                    ),
                    if (syncController.lastSyncBannerMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        syncController.lastSyncBannerMessage!,
                        style: AppTextStyles.caption(
                          context,
                          color: colors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    AppPrimaryButton(
                      label: isSyncing
                          ? 'Synchronising Queue...'
                          : queue.isEmpty
                              ? 'All Actions Synced'
                              : 'Sync Now (${queue.length})',
                      icon: Icons.sync_rounded,
                      isLoading: isSyncing,
                      onPressed: (isSyncing || queue.isEmpty)
                          ? null
                          : () => _handleSyncAll(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Pending Queue (${queue.length})',
                style: AppTextStyles.headingMedium(context),
              ),
              const SizedBox(height: 10),
              if (queue.isEmpty)
                const AppStateCard(
                  icon: Icons.cloud_done_rounded,
                  title: 'No Unsynchronised Actions',
                  description:
                      'All recorded attendance events have been processed in the simulated queue.',
                  tone: AppStateTone.success,
                )
              else
                ...queue.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PendingSyncItemCard(
                      item: item,
                      isSyncingAny: isSyncing,
                      onRetry: item.status == SyncItemStatus.failed
                          ? () => _handleRetrySingle(context, item)
                          : null,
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

class _SyncMetric extends StatelessWidget {
  const _SyncMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: AppTextStyles.caption(context)),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.tabularMeta(
            context,
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _PendingSyncItemCard extends StatelessWidget {
  const _PendingSyncItemCard({
    required this.item,
    required this.isSyncingAny,
    this.onRetry,
  });

  final PendingSyncAction item;
  final bool isSyncingAny;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isFailed = item.status == SyncItemStatus.failed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(
          color: isFailed ? colors.errorBorder : colors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.studentName,
                      style: AppTextStyles.cardTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.studentId} · Marked ${item.actionType.label}',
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
              SyncStatusBadge(status: item.status),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TripDirectionBadge(
                direction: item.tripDirection,
                compact: true,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.access_time_rounded,
                    size: 14,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Captured ${DateTimeHelper.formatTimeWithSeconds(item.capturedAt)}',
                    style: AppTextStyles.tabularMeta(
                      context,
                      color: colors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isFailed && item.errorMessage != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.errorBg,
                borderRadius: BorderRadius.circular(AppTheme.badgeRadius),
                border: Border.all(color: colors.errorBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.errorMessage} (Retries: ${item.retryCount})',
                    style: AppTextStyles.caption(
                      context,
                      color: colors.errorFg,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 8),
                    AppSecondaryButton(
                      label: 'Retry This Action',
                      icon: Icons.refresh_rounded,
                      fullWidth: false,
                      onPressed: isSyncingAny ? null : onRetry,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
