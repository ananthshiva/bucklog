import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/format/dates.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/common.dart';
import '../../services/backup/backup_codec.dart';
import '../../services/backup/backup_service.dart';

final backupServiceProvider = Provider(
  (ref) => BackupService(ref.watch(databaseProvider), ref.watch(photoStoreProvider)),
);

/// Back up to one encrypted file (Drive or phone storage, via Android's file
/// picker), and restore from one.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  String? _busy;

  Future<void> _backup() async {
    final password = await showDialog<String>(context: context, builder: (_) => const _NewPasswordDialog());
    if (password == null || !mounted) return;
    setState(() => _busy = 'Encrypting your payments and photos…');
    final messenger = ScaffoldMessenger.of(context);
    try {
      final now = ref.read(clockProvider)();
      final bytes = await ref.read(backupServiceProvider).create(password, now: now);
      if (!mounted) return;
      setState(() => _busy = 'Choose where to save it');
      final uri = await FilePicker.saveFile(
        fileName: 'bucklog-${DateFormat('yyyy-MM-dd').format(now)}.bucklog',
        bytes: bytes,
        dialogTitle: 'Save Bucklog backup',
      );
      if (uri == null) {
        messenger.showSnackBar(const SnackBar(content: Text('Backup not saved')));
        return;
      }
      await ref.read(settingsRepoProvider).setLastBackupAt(now);
      messenger.showSnackBar(const SnackBar(content: Text('Backup saved')));
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Backup failed. Try again.')));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _restore() async {
    final file = await FilePicker.pickFile(dialogTitle: 'Pick a Bucklog backup');
    if (file == null || !mounted) return;
    final bytes = await file.xFile.readAsBytes();
    if (!mounted) return;
    final service = ref.read(backupServiceProvider);
    OpenedBackup? opened;
    String? error;
    while (opened == null) {
      if (!mounted) return;
      final password = await showDialog<String>(
        context: context,
        builder: (_) => _PasswordDialog(error: error),
      );
      if (password == null || !mounted) return;
      setState(() => _busy = 'Unlocking the backup…');
      try {
        opened = await service.open(bytes, password);
      } on WrongPasswordException catch (e) {
        error = e.toString();
      } on BackupFormatException catch (e) {
        if (mounted) {
          setState(() => _busy = null);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
        }
        return;
      } finally {
        if (mounted) setState(() => _busy = null);
      }
    }
    if (!mounted) return;
    final s = opened.summary;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Replace what\'s on this phone?'),
        content: Text(
          'The backup from ${formatDayTime(s.createdAt)} has ${s.payments} payments and ${s.photos} photos. '
          'Everything currently in Bucklog on this phone will be replaced.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.danger),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = 'Restoring…');
    final messenger = ScaffoldMessenger.of(context);
    try {
      await service.restore(opened);
      messenger.showSnackBar(SnackBar(content: Text('Restored ${s.payments} payments')));
    } catch (e) {
      messenger.showSnackBar(const SnackBar(content: Text('Restore failed. Nothing was changed.')));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider).value;
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(title: const Text('Backup & restore')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(Space.page, 0, Space.page, Space.xxxl),
            children: [
              Text(
                'One encrypted file with all your payments and photos. Save it to Google Drive or your phone, '
                'and restore it on a new phone.',
                style: context.text.bodyLarge,
              ),
              const SizedBox(height: Space.md),
              Container(
                padding: const EdgeInsets.all(Space.md),
                decoration: BoxDecoration(color: c.warningSoft, borderRadius: Radii.field),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.key_rounded, color: c.warning, size: 20),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Text(
                        'The backup is locked with a password you choose. Bucklog has no copy of it: '
                        'if you forget the password, the backup can\'t be opened by anyone.',
                        style: context.text.bodySmall?.copyWith(color: c.ink),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.xl),
              SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.cloud_upload_outlined),
                      title: const Text('Back up now'),
                      subtitle: Text(
                        s?.lastBackupAt == null ? 'Never backed up' : 'Last backup ${formatDayTime(s!.lastBackupAt!)}',
                      ),
                      onTap: _busy == null ? _backup : null,
                    ),
                    const Divider(indent: Space.lg, endIndent: Space.lg),
                    ListTile(
                      leading: const Icon(Icons.settings_backup_restore_rounded),
                      title: const Text('Restore from a backup'),
                      subtitle: const Text('Replaces everything on this phone'),
                      onTap: _busy == null ? _restore : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_busy != null)
            Positioned.fill(
              child: ColoredBox(
                color: c.paper.withValues(alpha: 0.85),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: Space.lg),
                      Text(_busy!, style: context.text.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NewPasswordDialog extends StatefulWidget {
  const _NewPasswordDialog();

  @override
  State<_NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends State<_NewPasswordDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  bool _show = false;
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _submit() {
    if (_a.text.length < 8) {
      setState(() => _error = 'Use at least 8 characters');
    } else if (_a.text != _b.text) {
      setState(() => _error = 'The passwords don\'t match');
    } else {
      Navigator.pop(context, _a.text);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Set a backup password'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          controller: _a,
          autofocus: true,
          obscureText: !_show,
          decoration: InputDecoration(
            labelText: 'Password',
            suffixIcon: IconButton(
              tooltip: _show ? 'Hide password' : 'Show password',
              icon: Icon(_show ? Icons.visibility_off_rounded : Icons.visibility_rounded),
              onPressed: () => setState(() => _show = !_show),
            ),
          ),
        ),
        const SizedBox(height: Space.md),
        TextField(
          controller: _b,
          obscureText: !_show,
          onSubmitted: (_) => _submit(),
          decoration: InputDecoration(labelText: 'Repeat it', errorText: _error),
        ),
      ],
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      TextButton(onPressed: _submit, child: const Text('Back up')),
    ],
  );
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog({this.error});
  final String? error;

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Backup password'),
    content: TextField(
      controller: _c,
      autofocus: true,
      obscureText: true,
      onSubmitted: (v) => Navigator.pop(context, v),
      decoration: InputDecoration(labelText: 'Password', errorText: widget.error),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      TextButton(onPressed: () => Navigator.pop(context, _c.text), child: const Text('Unlock')),
    ],
  );
}
