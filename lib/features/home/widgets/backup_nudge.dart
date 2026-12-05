import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/theme/tokens.dart';

/// Shown once there is something worth losing: [threshold] confirmed
/// payments, never backed up, and not dismissed.
class BackupNudge extends ConsumerWidget {
  const BackupNudge({super.key, this.threshold = 20});
  final int threshold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value;
    final count = ref.watch(confirmedCountProvider).value ?? 0;
    if (s == null || s.lastBackupAt != null || s.backupNudgeDismissed || count < threshold) {
      return const SizedBox.shrink();
    }
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
      child: Material(
        color: context.scheme.primaryContainer,
        borderRadius: Radii.card,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.xs, Space.md),
          child: Row(
            children: [
              Icon(Icons.shield_outlined, color: context.scheme.onPrimaryContainer),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count payments live only on this phone',
                      style: context.text.titleSmall?.copyWith(color: context.scheme.onPrimaryContainer),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Make an encrypted backup so a lost phone does not mean lost history.',
                      style: context.text.bodySmall?.copyWith(color: c.inkMuted),
                    ),
                    const SizedBox(height: Space.xs),
                    Row(
                      children: [
                        FilledButton.tonal(
                          onPressed: () => context.push(Routes.backup),
                          child: const Text('Back up now'),
                        ),
                        const SizedBox(width: Space.sm),
                        TextButton(
                          onPressed: ref.read(settingsRepoProvider).dismissBackupNudge,
                          child: const Text('Not now'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
