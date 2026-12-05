import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/theme/tokens.dart';
import '../../services/upi/upi_apps.dart';

/// The person's pick from the UPI app sheet. [app] null = Android's chooser.
class UpiAppChoice {
  const UpiAppChoice(this.app);
  final UpiApp? app;
}

/// The preferred UPI app, or asks for one (first payment, or long-press on
/// Pay). Returns null if the person backs out.
Future<UpiAppChoice?> resolveUpiApp(
  BuildContext context,
  WidgetRef ref, {
  bool forceAsk = false,
}) async {
  final apps = await ref.read(installedUpiAppsProvider.future);
  final preferred = (await ref.read(settingsRepoProvider).read()).preferredUpiApp;
  if (!forceAsk && preferred != null) {
    final match = apps.where((a) => a.package == preferred).firstOrNull;
    if (match != null) return UpiAppChoice(match);
  }
  if (!context.mounted) return null;
  return showModalBottomSheet<UpiAppChoice>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => UpiAppPickerSheet(
      apps: apps,
      preferred: preferred,
      askToRemember: !forceAsk || preferred == null,
    ),
  );
}

class UpiAppPickerSheet extends ConsumerStatefulWidget {
  const UpiAppPickerSheet({
    super.key,
    required this.apps,
    this.preferred,
    this.askToRemember = true,
  });

  final List<UpiApp> apps;
  final String? preferred;
  final bool askToRemember;

  @override
  ConsumerState<UpiAppPickerSheet> createState() => _UpiAppPickerSheetState();
}

class _UpiAppPickerSheetState extends ConsumerState<UpiAppPickerSheet> {
  late bool _remember = widget.askToRemember;

  Future<void> _pick(UpiApp? app) async {
    if (app != null && _remember) {
      await ref.read(settingsRepoProvider).setPreferredUpiApp(app.package);
    }
    if (mounted) Navigator.of(context).pop(UpiAppChoice(app));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, Space.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xxl),
            child: Text('Pay with', style: context.text.headlineSmall),
          ),
          const SizedBox(height: Space.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xxl),
            child: Text(
              'You enter your PIN in your UPI app. Bucklog never sees it.',
              style: context.text.bodyMedium?.copyWith(color: c.inkMuted),
            ),
          ),
          const SizedBox(height: Space.md),
          if (widget.apps.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xxl, vertical: Space.md),
              child: Text(
                'No UPI apps were found on this phone.',
                style: context.text.bodyMedium,
              ),
            ),
          for (final app in widget.apps)
            ListTile(
              leading: UpiAppIcon(app: app),
              title: Text(app.shortName),
              subtitle: app.opensUpiLinks
                  ? null
                  : const Text('May not open payment links'),
              trailing: app.package == widget.preferred
                  ? Icon(Icons.check_circle_rounded, color: context.scheme.primary)
                  : null,
              onTap: () => _pick(app),
            ),
          ListTile(
            leading: const _ChooserIcon(),
            title: const Text('Let Android ask'),
            subtitle: const Text('Pick from every app that can pay'),
            onTap: () => _pick(null),
          ),
          if (widget.apps.isNotEmpty)
            SwitchListTile(
              value: _remember,
              onChanged: (v) => setState(() => _remember = v),
              title: const Text('Use this app every time'),
              subtitle: const Text('Long-press Pay to choose another app'),
            ),
        ],
      ),
    );
  }
}

class UpiAppIcon extends StatelessWidget {
  const UpiAppIcon({super.key, required this.app, this.size = 40});
  final UpiApp app;
  final double size;

  @override
  Widget build(BuildContext context) {
    final icon = app.icon;
    if (icon != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.25),
        child: Image.memory(icon, width: size, height: size, gaplessPlayback: true),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      alignment: Alignment.center,
      child: Text(
        app.shortName.substring(0, 1),
        style: context.text.titleMedium?.copyWith(
          color: context.scheme.onPrimaryContainer,
        ),
      ),
    );
  }
}

class _ChooserIcon extends StatelessWidget {
  const _ChooserIcon();

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: context.colors.sunken,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Icon(Icons.apps_rounded, color: context.colors.inkMuted),
  );
}
