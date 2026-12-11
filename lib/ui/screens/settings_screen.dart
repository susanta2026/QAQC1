import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/audit_models.dart';
import '../../providers/app_provider.dart';
import '../../services/sync_service.dart';
import '../widgets/signature_pad_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _nameCtrl = TextEditingController();
  final _qualCtrl = TextEditingController();
  final _compCtrl = TextEditingController();
  final _syncUrlCtrl = TextEditingController();
  final _newChecklistCtrl = TextEditingController();
  String _signatureB64 = '';
  bool _cloudEnabled = false;
  SyncConflictPolicy _conflictPolicy = SyncConflictPolicy.manualReview;
  String _syncMsg = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final prof = context.read<AppProvider>().inspectorProfile;
    if (prof != null) {
      _nameCtrl.text = prof.name;
      _qualCtrl.text = prof.qualification;
      _compCtrl.text = prof.company;
      _signatureB64 = prof.signatureBase64;
    }
    _cloudEnabled = SyncService.instance.status.cloudEnabled;
    _syncUrlCtrl.text = SyncService.instance.status.endpointUrl;
    _conflictPolicy = SyncService.instance.status.conflictPolicy;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Settings & Inspector Profile',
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
                  const Text('Inspector Profile & Digital Signature',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      SizedBox(
                        width: 240,
                        child: TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Inspector Name'),
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: TextField(
                          controller: _qualCtrl,
                          decoration: const InputDecoration(
                              labelText: 'Qualification (e.g. CSWIP 3.1 / PT II)'),
                        ),
                      ),
                      SizedBox(
                        width: 240,
                        child: TextField(
                          controller: _compCtrl,
                          decoration:
                              const InputDecoration(labelText: 'Company Name'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.draw),
                        label: const Text('Capture Digital Signature'),
                        onPressed: () async {
                          final b64 = await showDialog<String>(
                            context: context,
                            builder: (_) => const SignaturePadDialog(),
                          );
                          if (b64 != null) {
                            setState(() => _signatureB64 = b64);
                          }
                        },
                      ),
                      const SizedBox(width: 12),
                      if (_signatureB64.isNotEmpty)
                        Image.memory(base64Decode(_signatureB64), height: 48),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () async {
                      await p.saveInspectorProfile(InspectorProfile(
                        id: p.inspectorProfile?.id ?? 'default_inspector',
                        name: _nameCtrl.text.trim(),
                        qualification: _qualCtrl.text.trim(),
                        company: _compCtrl.text.trim(),
                        signatureBase64: _signatureB64,
                        updatedAt: DateTime.now().toIso8601String(),
                      ));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Inspector profile saved.')));
                      }
                    },
                    child: const Text('Save Profile'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (p.activeProject != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Custom Physical Checklist (${p.activeProject!.projectNumber})',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: p.projectChecklistTemplate
                          .map((item) => Chip(
                                label: Text(item),
                                onDeleted: () {
                                  final updated = List<String>.from(
                                      p.projectChecklistTemplate)
                                    ..remove(item);
                                  p.saveCustomChecklist(updated);
                                },
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox(
                          width: 260,
                          child: TextField(
                            controller: _newChecklistCtrl,
                            decoration: const InputDecoration(
                                hintText: 'Add custom checklist item...'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            final text = _newChecklistCtrl.text.trim();
                            if (text.isEmpty) return;
                            final updated =
                                List<String>.from(p.projectChecklistTemplate)
                                  ..add(text);
                            p.saveCustomChecklist(updated);
                            _newChecklistCtrl.clear();
                          },
                          child: const Text('Add'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Optional Cloud Synchronization (Offline-First)',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  SwitchListTile(
                    title: const Text('Enable Cloud Sync when online'),
                    subtitle: const Text(
                        'Local SQLite remains primary; syncs when connection is available.'),
                    value: _cloudEnabled,
                    onChanged: (v) => setState(() => _cloudEnabled = v),
                  ),
                  TextField(
                    controller: _syncUrlCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Sync API Endpoint (Optional)'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<SyncConflictPolicy>(
                    value: _conflictPolicy,
                    decoration: const InputDecoration(
                        labelText: 'Conflict Resolution Policy'),
                    items: const [
                      DropdownMenuItem(
                          value: SyncConflictPolicy.manualReview,
                          child: Text('Manual Review')),
                      DropdownMenuItem(
                          value: SyncConflictPolicy.keepLocal,
                          child: Text('Prefer Local Device Data')),
                      DropdownMenuItem(
                          value: SyncConflictPolicy.keepRemote,
                          child: Text('Prefer Remote Server Data')),
                    ],
                    onChanged: (v) => setState(() =>
                        _conflictPolicy = v ?? SyncConflictPolicy.manualReview),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.sync),
                    label: const Text('Save & Run Sync Check'),
                    onPressed: () async {
                      SyncService.instance.configure(
                        enabled: _cloudEnabled,
                        endpointUrl: _syncUrlCtrl.text.trim(),
                        policy: _conflictPolicy,
                      );
                      final msg = await SyncService.instance.syncNow();
                      setState(() => _syncMsg = msg);
                    },
                  ),
                  if (_syncMsg.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(_syncMsg,
                        style: const TextStyle(color: AppTheme.navyBlue)),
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
