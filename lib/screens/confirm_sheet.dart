import 'package:material_ui/material_ui.dart';

import '../data/attempt_log.dart';
import '../domain/upi_qr.dart';

/// The "Did it go through?" sheet. The answer is what counts; the UPI app's
/// own result is shown only so the spike can compare the two.
Future<void> askDidItGoThrough(
  BuildContext context,
  Attempt a,
  AttemptLog log, {
  bool fromEarlierSession = false,
}) async {
  final note = TextEditingController(text: a.note);
  final outcome = await showModalBottomSheet<Outcome>(
    context: context,
    isScrollControlled: true,
    isDismissible: false,
    enableDrag: false,
    builder: (c) {
      final t = Theme.of(c).textTheme;
      return Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          20 + MediaQuery.of(c).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (fromEarlierSession)
              Text('From an earlier session', style: t.labelMedium),
            Text(
              'Did ₹${formatPaise(a.amountPaise)} via ${a.app} go through?',
              style: t.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(a.cell, style: t.bodySmall),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              color: Theme.of(c).colorScheme.surfaceContainerHighest,
              child: Text(
                a.result == null
                    ? 'UPI app returned: nothing (app was closed before it came back)'
                    : 'UPI app returned: ${a.result!.summary}'
                          '${a.result!.extras.isEmpty ? '' : '\n${a.result!.extras}'}',
                style: t.bodySmall?.copyWith(fontFamily: 'monospace'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: note,
              decoration: const InputDecoration(
                labelText: 'Note (error text, warning shown, e.g. U16)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(c, Outcome.paid),
              child: const Text('Yes, it went through'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(c, Outcome.notPaid),
              child: const Text("No, I backed out / it failed"),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.pop(c, Outcome.blocked),
              child: const Text('UPI app refused or warned'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('Ask me later (stays Pending)'),
            ),
          ],
        ),
      );
    },
  );
  a.note = note.text.trim();
  if (outcome != null) a.outcome = outcome;
  await log.save(a);
}
