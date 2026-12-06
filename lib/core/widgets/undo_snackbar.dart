import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class UndoSnackBar {
  const UndoSnackBar._();

  static void show({
    required BuildContext context,
    required String message,
    VoidCallback? onUndo,
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final colors = AppColors.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: Text(
          message,
          style: AppTextStyles.bodyMedium(
            context,
            color: colors.textOnDark,
          ),
        ),
        action: onUndo != null
            ? SnackBarAction(
                label: 'UNDO',
                textColor: colors.secondaryLight,
                onPressed: onUndo,
              )
            : null,
      ),
    );
  }
}
