import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/storage_service.dart';

class DocumentManagementScreen extends StatefulWidget {
  const DocumentManagementScreen({super.key});

  @override
  State<DocumentManagementScreen> createState() =>
      _DocumentManagementScreenState();
}

class _DocumentManagementScreenState extends State<DocumentManagementScreen> {
  String _search = '';
  List<FileSystemEntity> _files = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadFiles();
  }

  Future<void> _loadFiles() async {
    final proj = context.read<AppProvider>().activeProject;
    if (proj == null) return;
    final list = await StorageService.instance
        .listProjectFiles(proj.projectNumber, proj.projectName);
    if (mounted) setState(() => _files = list);
  }

  Future<void> _renameFile(File file) async {
    final ctrl = TextEditingController(text: p.basename(file.path));
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename File'),
        content: TextField(controller: ctrl),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Rename')),
        ],
      ),
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      final newPath = p.join(file.parent.path, ctrl.text.trim());
      await file.rename(newPath);
      await _loadFiles();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AppProvider>();
    if (prov.activeProject == null) {
      return const Center(child: Text('Please select a Project first.'));
    }
    final filtered = _files.where((f) {
      if (_search.isEmpty) return true;
      return f.path.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Project Document Management',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navyBlue)),
              ),
              SizedBox(
                width: 240,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search files...',
                    prefixIcon: Icon(Icons.search, size: 18),
                  ),
                  onChanged: (v) => setState(() => _search = v.trim()),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                  icon: const Icon(Icons.refresh), onPressed: _loadFiles),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text(
                          'No files stored in this project folder yet.'))
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (ctx, i) {
                        final f = File(filtered[i].path);
                        final name = p.basename(f.path);
                        final folder = p.basename(f.parent.path);
                        return ListTile(
                          leading: Icon(
                            name.endsWith('.pdf')
                                ? Icons.picture_as_pdf
                                : name.endsWith('.xlsx')
                                    ? Icons.table_view
                                    : name.endsWith('.docx')
                                        ? Icons.description
                                        : Icons.image,
                            color: AppTheme.navyBlue,
                          ),
                          title: Text(name),
                          subtitle: Text('$folder • ${f.path}'),
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              IconButton(
                                tooltip: 'Open / Preview',
                                icon: const Icon(Icons.open_in_new),
                                onPressed: () => OpenFilex.open(f.path),
                              ),
                              IconButton(
                                tooltip: 'Share / Export',
                                icon: const Icon(Icons.share),
                                onPressed: () =>
                                    Share.shareXFiles([XFile(f.path)]),
                              ),
                              IconButton(
                                tooltip: 'Rename',
                                icon: const Icon(Icons.edit),
                                onPressed: () => _renameFile(f),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.red),
                                onPressed: () async {
                                  await f.delete();
                                  await _loadFiles();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
