import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../split/share_split.dart' show editMyUpiId;

import '../../app/providers.dart';
import '../../app/routes.dart';
import '../../core/data/settings_repository.dart';
import '../../core/theme/tokens.dart';
import '../../services/upi/upi_apps.dart';
import '../../services/security/device_auth.dart';
import '../history/history_filters.dart';
import '../lock/app_lock.dart';
import '../pay/upi_app_picker.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider).value ?? const AppSettings();
    final apps = ref.watch(installedUpiAppsProvider).value ?? const <UpiApp>[];
    final repo = ref.read(settingsRepoProvider);
    final preferred = apps.where((a) => a.package == s.preferredUpiApp).firstOrNull;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.xxxl),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.page, Space.md, Space.page, Space.sm),
              child: Text('Settings', style: context.text.headlineMedium),
            ),
            _Group(
              title: 'Paying',
              children: [
                ListTile(
                  leading: preferred == null
                      ? const Icon(Icons.account_balance_wallet_outlined)
                      : UpiAppIcon(app: preferred, size: 28),
                  title: const Text('Preferred UPI app'),
                  subtitle: Text(
                    preferred?.shortName ??
                        (s.preferredUpiApp == null
                            ? 'Asked on your first payment'
                            : knownUpiApps[s.preferredUpiApp] ?? s.preferredUpiApp!),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => resolveUpiApp(context, ref, forceAsk: true),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.photo_camera_outlined),
                  title: const Text('Photo on payment screen'),
                  subtitle: const Text('A live camera panel to snap the bill or item'),
                  value: s.photoOnPayment,
                  onChanged: repo.setPhotoOnPayment,
                ),
                ListTile(
                  leading: const Icon(Icons.alternate_email_rounded),
                  title: const Text('Your UPI ID'),
                  subtitle: Text(s.myUpiId ?? 'Adds a pay-me QR when you share a split'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => editMyUpiId(context, ref),
                ),
              ],
            ),
            _Group(
              title: 'Budgets',
              children: [
                ListTile(
                  leading: const Icon(Icons.sell_outlined),
                  title: const Text('Tags & budgets'),
                  subtitle: const Text('Add, rename, recolour, set monthly limits'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.budgets),
                ),
                ListTile(
                  leading: const Icon(Icons.event_repeat_rounded),
                  title: const Text('Budget month starts on'),
                  subtitle: Text(
                    s.budgetStartDay == 1 ? 'The 1st (calendar month)' : 'The ${_ordinal(s.budgetStartDay)}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickStartDay(context, ref, s.budgetStartDay),
                ),
              ],
            ),
            _Group(
              title: 'Security',
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.lock_outline_rounded),
                  title: const Text('App lock'),
                  subtitle: const Text('Fingerprint, face or phone PIN when opening, and after 5 minutes away'),
                  value: s.appLock,
                  onChanged: (on) => _toggleLock(context, ref, on),
                ),
              ],
            ),
            _Group(
              title: 'Your data',
              children: [
                ListTile(
                  leading: const Icon(Icons.cloud_upload_outlined),
                  title: const Text('Backup & restore'),
                  subtitle: Text(
                    s.lastBackupAt == null ? 'Not backed up yet' : 'Encrypted file on Drive or your phone',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.backup),
                ),
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Import statement'),
                  subtitle: const Text('Add expenses from Paytm, PhonePe or Google Pay history'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.importStatement),
                ),
                ListTile(
                  leading: const Icon(Icons.table_view_outlined),
                  title: const Text('Export payments'),
                  subtitle: const Text('A CSV file through the share sheet'),
                  onTap: () => exportCsv(context, ref),
                ),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: const Text('Privacy'),
                  subtitle: const Text('What stays on your phone, and what doesn\'t'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.privacy),
                ),
              ],
            ),
            _Group(
              title: 'Appearance',
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: ThemeMode.system, label: Text('System')),
                      ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                      ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                    ],
                    selected: {s.themeMode},
                    onSelectionChanged: (v) => repo.setThemeMode(v.first),
                  ),
                ),
              ],
            ),
            _Group(
              title: 'About',
              children: [
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Open-source licences'),
                  subtitle: const Text('The software Bucklog is built with'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showLicensePage(context: context, applicationName: 'Bucklog'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleLock(BuildContext context, WidgetRef ref, bool on) async {
    final auth = ref.read(deviceAuthProvider);
    final messenger = ScaffoldMessenger.of(context);
    if (on && !await auth.isAvailable()) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Set a screen lock on your phone first, then turn this on.')),
      );
      return;
    }
    final r = await auth.authenticate(on ? 'Turn on app lock' : 'Turn off app lock');
    if (r == AuthOutcome.ok) {
      await ref.read(settingsRepoProvider).setAppLock(on);
    } else if (r == AuthOutcome.unavailable) {
      messenger.showSnackBar(const SnackBar(content: Text('Your phone\'s screen lock isn\'t available.')));
    }
  }

  static String _ordinal(int n) {
    if (n >= 11 && n <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }

  Future<void> _pickStartDay(BuildContext context, WidgetRef ref, int current) async {
    final day = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(Space.xxl, 0, Space.xxl, Space.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Budget month starts on', style: context.text.headlineSmall),
            const SizedBox(height: Space.xs),
            Text(
              'Pick your salary day to budget from payday to payday.',
              style: context.text.bodyMedium?.copyWith(color: context.colors.inkMuted),
            ),
            const SizedBox(height: Space.lg),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var d = 1; d <= 28; d++)
                  Material(
                    color: d == current ? context.scheme.primary : context.colors.sunken,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => Navigator.pop(context, d),
                      child: Center(
                        child: Text(
                          '$d',
                          style: context.text.labelLarge?.copyWith(
                            color: d == current ? context.scheme.onPrimary : context.colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
    if (day != null) await ref.read(settingsRepoProvider).setBudgetStartDay(day);
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xs, 0, 0, Space.sm),
            child: Text(
              title.toUpperCase(),
              style: context.text.labelSmall?.copyWith(color: context.colors.inkMuted),
            ),
          ),
          Material(
            color: context.colors.card,
            shape: RoundedRectangleBorder(
              borderRadius: Radii.card,
              side: BorderSide(color: context.colors.line),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
