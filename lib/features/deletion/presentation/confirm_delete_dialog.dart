import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format_bytes.dart';

Future<bool?> showConfirmDeleteDialog(
  BuildContext context, {
  required int itemCount,
  int totalBytes = 0,
}) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.delete_forever_outlined, color: AppColors.pencilBright, size: 28),
      title: Text('Delete $itemCount ${itemCount == 1 ? 'item' : 'items'} permanently?'),
      content: Text(
        "They'll be removed from your phone and can't be recovered"
        '${totalBytes > 0 ? ', freeing ${formatBytes(totalBytes)}' : ''}. '
        'Android may ask you to allow this once more.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.pencil,
            foregroundColor: Colors.white,
            minimumSize: const Size(96, 48),
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}
