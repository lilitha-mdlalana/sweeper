import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const _facts = [
    (Icons.cloud_off_outlined, 'Nothing is uploaded', 'Photos are never sent to a server.'),
    (Icons.no_accounts_outlined, 'No account', 'There is nothing to sign in to.'),
    (Icons.smartphone_outlined, 'Processed on this device', 'Thumbnails and decisions stay local.'),
    (Icons.task_alt, 'You confirm every deletion', 'A swipe only marks a photo.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('privacy-screen'),
      appBar: AppBar(title: const Text('Privacy')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text('Stays on your phone.', style: AppTextStyles.display(size: 44)),
            const SizedBox(height: 28),
            for (final (icon, title, body) in _facts)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.hairline)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(icon, color: AppColors.boneMuted, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: AppTextStyles.body(size: 17, weight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text(body, style: AppTextStyles.bodySecondary(size: 15)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.strip,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Why Sweep asks for photo access',
                      style: AppTextStyles.body(size: 17, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(
                    'Android requires this permission before any app can read your gallery. '
                    'Sweep uses it only to show your photos as frames, and to delete the ones you confirm.',
                    style: AppTextStyles.bodySecondary(size: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: openAppSettings,
              child: const Text('Open Android settings'),
            ),
          ],
        ),
      ),
    );
  }
}
