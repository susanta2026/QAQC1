import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/backup_service.dart';

class BackupRestoreScreen extends StatefulWidget {
  const BackupRestoreScreen({super.key});

  @override
  State<BackupRestoreScreen> createState() => _BackupRestoreScreenState();
}

class _BackupRestoreScreenState extends State<BackupRestoreScreen> {
  bool _busy = false;
  String _lastResult = '';

  Future<void> _createBackup() async {
    setState(() => _busy = true);
    try {
      final path = await BackupService.instance.exportFullBackup();
      setState(() => _lastResult = 'Backup created successfully:\n$path');
      if (mounted) {
        await Share.shareXFiles([XFile(path)], text: 'Q-Inspect Full Backup');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );
    if (res == null || res.files.single.path == null) return;
    setState(() => _busy = true);
    try {
      final count =
          await BackupService.instance.restoreFullBackup(res.files.single.path!);
      if (mounted) {
        await context.read<AppProvider>().initialize();
        setState(() =>
            _lastResult = 'Restored $count database records and project files.');
      }
    } catch (e) {
      setState(() => _lastResult = 'Restore failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Backup & Restore',
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.navyBlue)),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Full Offline Backup (Database + Original Photos + Certificates + Reports)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Exports all SQLite tables and project folder files into a portable ZIP archive that can be restored on any Android or Desktop device.',
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: _busy ? null : _createBackup,
                        icon: const Icon(Icons.archive),
                        label: const Text('Export Full Backup (.zip)'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _restoreBackup,
                        icon: const Icon(Icons.restore),
                        label: const Text('Restore from Backup (.zip)'),
                      ),
                    ],
                  ),
                  if (_busy) ...[
                    const SizedBox(height: 16),
                    const LinearProgressIndicator(),
                  ],
                  if (_lastResult.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: AppTheme.lightGray,
                      child: Text(_lastResult),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
