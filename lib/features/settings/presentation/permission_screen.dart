import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/grease_pencil_mark.dart';
import '../../gallery/domain/swipe_action.dart';

class PermissionScreen extends StatelessWidget {
  final VoidCallback onAllowPressed;
  final VoidCallback onPrivacyPressed;
  final bool permanentlyDenied;

  const PermissionScreen({
    super.key,
    required this.onAllowPressed,
    required this.onPrivacyPressed,
    this.permanentlyDenied = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('permission-screen'),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 40),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _SampleStrip(),
                    const SizedBox(height: 40),
                    Text('Your photos never leave this phone.',
                        style: AppTextStyles.display(size: 44)),
                    const SizedBox(height: 16),
                    Text(
                      permanentlyDenied
                          ? 'Photo access is turned off. Turn it on in Android settings to use Sweep.'
                          : 'Sweep shows your photos one frame at a time so you can mark what to let go. '
                              'It needs access to your gallery for that, and everything happens on this device.',
                      style: AppTextStyles.bodySecondary(size: 16),
                    ),
                    const Spacer(),
                    const SizedBox(height: 32),
                    FilledButton(
                      onPressed: onAllowPressed,
                      child: Text(permanentlyDenied ? 'Open Android settings' : 'Allow photo access'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: onPrivacyPressed,
                      child: const Text('Read the privacy details'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Three empty frames already marked up: a rejected one, a kept one and a
/// favourite. It shows what Sweep does before it has any photos to show.
class _SampleStrip extends StatelessWidget {
  const _SampleStrip();

  @override
  Widget build(BuildContext context) {
    const marks = [SwipeAction.delete, SwipeAction.keep, SwipeAction.favourite];
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.fromLTRB(8, 18, 8, 14),
        decoration: BoxDecoration(
          color: AppColors.strip,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            for (var i = 0; i < marks.length; i++) ...[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 120,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.raised,
                          borderRadius: BorderRadius.circular(2),
                        ),
                        alignment: Alignment.center,
                        child: GreasePencilMark(kind: marks[i], size: 56),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('▸ ${i + 1}', style: AppTextStyles.edge(size: 11)),
                  ],
                ),
              ),
              if (i < marks.length - 1) const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }
}
