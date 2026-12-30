import 'package:material_ui/material_ui.dart';

import '../../core/theme/tokens.dart';

/// The spec's privacy table, in plain words.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static const _rows = [
    (Icons.receipt_long_outlined, 'Payments, tags, notes, budgets', 'On your phone, encrypted', 'Only in a backup or export you make'),
    (Icons.photo_outlined, 'Payment and bill photos', 'In Bucklog\'s private folder, not your gallery', 'Only in a backup you make'),
    (Icons.place_outlined, 'Location', 'On your phone, encrypted', 'Only in a backup or export you make'),
    (Icons.receipt_outlined, 'Bill text', 'Read on your phone', 'Sent to Google\'s Gemini if you split with AI'),
    (Icons.chat_bubble_outline_rounded, 'Your split instruction', 'Typed on your phone', 'Sent to Google\'s Gemini if you split with AI'),
    (Icons.contacts_outlined, 'Contacts', 'Never read', 'Never'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xxxl),
        children: [
          Text(
            'Your data stays on your phone. No account, no sign-up, no ads, and Bucklog itself collects nothing.',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: Space.sm),
          Text(
            'Bucklog never touches money or your UPI PIN: you always pay in your own UPI app.',
            style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: Space.xl),
          for (final (icon, what, where, leaves) in _rows)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.md),
              child: Container(
                padding: const EdgeInsets.all(Space.lg),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: Radii.card,
                  border: Border.all(color: c.line),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: context.scheme.primary),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(what, style: context.text.titleSmall),
                          const SizedBox(height: 4),
                          Text(where, style: context.text.bodySmall?.copyWith(color: c.inkMuted)),
                          const SizedBox(height: 2),
                          Text(
                            'Leaves the phone: $leaves',
                            style: context.text.bodySmall?.copyWith(
                              color: leaves == 'Never' ? c.positive : c.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: Space.md),
          Text(
            'AI splitting is only in builds set up for it. Google handles what is sent under its Gemini API terms, and on the free tier may use it to improve its products.',
            style: context.text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: Space.sm),
          Text(
            'Bills are scanned and read on your phone by Google\'s ML Kit, which reports device details and usage statistics to Google.',
            style: context.text.bodySmall?.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: Space.sm),
          Text(
            'Map tiles come from OpenStreetMap when you open the map, which tells their servers the area you are looking at.',
            style: context.text.bodySmall?.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}
