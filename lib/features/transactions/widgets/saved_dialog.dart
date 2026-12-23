import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';

Future<void> showSavedDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String numberLabel,
  required String newLabel,
  required Future<void> Function() onPrint,
}) {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(title, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, size: 60, color: AppColors.primary),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(numberLabel, textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(newLabel),
        ),
        ElevatedButton.icon(
          onPressed: () async {
            try {
              await onPrint();
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            } catch (e) {
              if (!dialogContext.mounted) return;
              ScaffoldMessenger.of(dialogContext).showSnackBar(
                SnackBar(
                  content: Text(AppStrings.printError(e)),
                  backgroundColor: AppColors.danger,
                ),
              );
            }
          },
          icon: const Icon(Icons.print),
          label: const Text(AppStrings.print),
        ),
      ],
    ),
  );
}
