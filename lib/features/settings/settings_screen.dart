import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/app_lock.dart';
import '../../data/app_settings.dart';
import '../../data/config_backup_service.dart';
import '../../data/item_repository.dart';

/// Directory picker with graceful fallback: Android's SAF-backed
/// getDirectoryPath() is known-unreliable on Android 11+ - it can silently
/// return null for an otherwise-valid folder. When that happens this just
/// leaves the field as-is so manual typing still works, rather than
/// presenting the picker as the only way in.
Future<void> _browseForFolder(BuildContext context, TextEditingController controller) async {
  final path = await FilePicker.platform.getDirectoryPath();
  if (path != null) {
    controller.text = path;
  } else if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Couldn't open the folder picker - enter the path manually")),
    );
  }
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _urlController;
  late final TextEditingController _tokenController;
  late final TextEditingController _folderController;

  bool _backingUp = false;
  bool _restoring = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _urlController = TextEditingController(text: settings.backendUrl ?? '');
    _tokenController = TextEditingController(text: settings.token ?? '');
    _folderController = TextEditingController(text: ConfigBackupService.defaultFolder);
    ConfigBackupService.instance.getFolder().then((folder) {
      if (mounted) setState(() => _folderController.text = folder);
    });
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    _folderController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await ref
        .read(settingsProvider.notifier)
        .save(backendUrl: _urlController.text.trim(), token: _tokenController.text.trim());
    if (mounted) await ref.read(itemRepositoryProvider.notifier).refresh();
  }

  Future<void> _backup() async {
    setState(() => _backingUp = true);
    await ConfigBackupService.instance.setFolder(_folderController.text.trim());
    final result = await ConfigBackupService.instance.backupNow(ref.read(settingsProvider));
    if (!mounted) return;
    setState(() => _backingUp = false);

    final message = switch (result) {
      BackupResult.success => 'Backed up to ${_folderController.text.trim()}',
      BackupResult.permissionDenied => 'Storage permission required',
      BackupResult.error => 'Backup failed — save your settings first',
    };
    if (result == BackupResult.permissionDenied) {
      await ConfigBackupService.instance.requestStoragePermission();
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _restore() async {
    setState(() => _restoring = true);
    final result = await ConfigBackupService.instance.restoreNow(ref.read(settingsProvider.notifier));
    if (!mounted) return;
    setState(() => _restoring = false);

    if (result == RestoreResult.success) {
      final settings = ref.read(settingsProvider);
      _urlController.text = settings.backendUrl ?? '';
      _tokenController.text = settings.token ?? '';
      await ref.read(itemRepositoryProvider.notifier).refresh();
    }

    final message = switch (result) {
      RestoreResult.success => 'Configuration restored',
      RestoreResult.cancelled => null,
      RestoreResult.invalidFile => 'Not a valid ledger_config.json backup',
      RestoreResult.error => 'Restore failed',
    };
    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('ledger-backend', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _urlController,
            decoration: const InputDecoration(labelText: 'Backend URL', hintText: 'https://ledger.tail.example.org'),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _tokenController,
            decoration: const InputDecoration(labelText: 'Bearer token'),
            obscureText: true,
          ),
          const SizedBox(height: 24),
          FilledButton(onPressed: _save, child: const Text('Save')),
          const SizedBox(height: 32),
          const Divider(),
          const SizedBox(height: 8),
          Text('Security', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Consumer(
            builder: (context, ref, _) {
              final lockEnabled = ref.watch(appLockEnabledProvider);
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Require unlock to open app'),
                subtitle: const Text('Biometric or device PIN, checked on launch and on returning to the app'),
                value: lockEnabled,
                onChanged: (v) => ref.read(appLockEnabledProvider.notifier).setEnabled(v),
              );
            },
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 8),
          Text('Backup', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Saves your backend URL + token to a plain file on this device '
            '(e.g. for Syncthing). Ledger has no local database - the note '
            'is the only source of truth - so this is the only thing worth '
            'backing up. The token grants access to ledger-backend only, '
            "not Joplin directly, and can be rotated any time — but it's "
            "still a real credential, so don't sync this folder somewhere "
            "you wouldn't put a password.",
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _folderController,
            decoration: InputDecoration(
              labelText: 'Backup folder',
              suffixIcon: IconButton(
                icon: const Icon(Icons.folder_open),
                tooltip: 'Browse',
                onPressed: () => _browseForFolder(context, _folderController),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _backingUp ? null : _backup,
                  child: _backingUp
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Back up now'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: _restoring ? null : _restore,
                  child: _restoring
                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Restore...'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
