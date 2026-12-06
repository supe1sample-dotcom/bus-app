import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/theme/app_theme.dart';

/// Header/dashboard indicator displaying connectivity and unsynchronised count,
/// opening the Offline Sync screen on tap.
class OfflineIndicator extends StatelessWidget {
  const OfflineIndicator({
    super.key,
    required this.isOnline,
    required this.unsynchronisedCount,
    required this.failedCount,
    required this.isSyncing,
    required this.onTap,
    this.onDarkHeader = false,
  });

  final bool isOnline;
  final int unsynchronisedCount;
  final int failedCount;
  final bool isSyncing;
  final VoidCallback onTap;
  final bool onDarkHeader;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    final IconData icon;
    final String label;
    final Color fg;
    final Color bg;
    final Color border;

    if (isSyncing) {
      icon = Icons.sync_rounded;
      label = 'Syncing ($unsynchronisedCount)';
      fg = onDarkHeader ? colors.textOnDark : colors.infoFg;
      bg = onDarkHeader ? colors.primaryLight : colors.infoBg;
      border = onDarkHeader
          ? colors.textOnDarkMuted.withValues(alpha: 0.35)
          : colors.infoBorder;
    } else if (!isOnline) {
      icon = Icons.cloud_off_rounded;
      label = 'Offline · $unsynchronisedCount';
      fg = onDarkHeader ? colors.textOnDark : colors.warningFg;
      bg = onDarkHeader ? colors.warningFg : colors.warningBg;
      border = onDarkHeader
          ? colors.textOnDark.withValues(alpha: 0.35)
          : colors.warningBorder;
    } else if (failedCount > 0) {
      icon = Icons.warning_amber_rounded;
      label = 'Sync · $unsynchronisedCount';
      fg = onDarkHeader ? colors.textOnDark : colors.warningFg;
      bg = onDarkHeader ? colors.primaryLight : colors.warningBg;
      border = onDarkHeader
          ? colors.warningBorder.withValues(alpha: 0.7)
          : colors.warningBorder;
    } else if (unsynchronisedCount > 0) {
      icon = Icons.cloud_upload_outlined;
      label = 'Queue · $unsynchronisedCount';
      fg = onDarkHeader ? colors.textOnDark : colors.secondary;
      bg = onDarkHeader ? colors.primaryLight : colors.secondarySoft;
      border = onDarkHeader
          ? colors.textOnDarkMuted.withValues(alpha: 0.35)
          : colors.secondary.withValues(alpha: 0.35);
    } else {
      icon = Icons.cloud_done_rounded;
      label = 'Online';
      fg = onDarkHeader ? colors.textOnDark : colors.successFg;
      bg = onDarkHeader ? colors.primaryLight : colors.successBg;
      border = onDarkHeader
          ? colors.textOnDarkMuted.withValues(alpha: 0.35)
          : colors.successBorder;
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.tabularMeta(
                  context,
                  color: fg,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
