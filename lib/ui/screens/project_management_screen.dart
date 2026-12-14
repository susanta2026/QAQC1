import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/project_model.dart';
import '../../providers/app_provider.dart';

class ProjectManagementScreen extends StatefulWidget {
  const ProjectManagementScreen({super.key});

  @override
  State<ProjectManagementScreen> createState() =>
      _ProjectManagementScreenState();
}

class _ProjectManagementScreenState extends State<ProjectManagementScreen> {
  String _search = '';
  bool _showArchived = false;

  Future<void> _showProjectDialog(BuildContext context,
      {ProjectModel? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.projectName ?? '');
    final numCtrl = TextEditingController(text: existing?.projectNumber ?? '');
    final clientCtrl = TextEditingController(text: existing?.clientOwner ?? '');
    final contractorCtrl =
        TextEditingController(text: existing?.contractor ?? '');
    final vendorCtrl =
        TextEditingController(text: existing?.vendorManufacturer ?? '');
    final locCtrl =
        TextEditingController(text: existing?.projectLocation ?? '');
    final dateCtrl = TextEditingController(
        text: existing?.projectStartDate ??
            DateTime.now().toIso8601String().substring(0, 10));
    final descCtrl =
        TextEditingController(text: existing?.projectDescription ?? '');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Create New Project' : 'Edit Project'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                    controller: numCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Project Number *')),
                const SizedBox(height: 10),
                TextField(
                    controller: nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Project Name *')),
                const SizedBox(height: 10),
                TextField(
                    controller: clientCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Client / Owner')),
                const SizedBox(height: 10),
                TextField(
                    controller: contractorCtrl,
                    decoration: const InputDecoration(labelText: 'Contractor')),
                const SizedBox(height: 10),
                TextField(
                    controller: vendorCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Vendor / Manufacturer')),
                const SizedBox(height: 10),
                TextField(
                    controller: locCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Project Location')),
                const SizedBox(height: 10),
                TextField(
                    controller: dateCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Project Start Date (YYYY-MM-DD)')),
                const SizedBox(height: 10),
                TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        labelText: 'Project Description')),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty || numCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                    content:
                        Text('Project Number and Project Name are required.')));
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('Save Project'),
          ),
        ],
      ),
    );

    if (saved == true && context.mounted) {
      final now = IdGenerator.nowIso();
      final model = ProjectModel(
        id: existing?.id ?? IdGenerator.newUuid(),
        projectName: nameCtrl.text.trim(),
        projectNumber: numCtrl.text.trim(),
        clientOwner: clientCtrl.text.trim(),
        contractor: contractorCtrl.text.trim(),
        vendorManufacturer: vendorCtrl.text.trim(),
        projectLocation: locCtrl.text.trim(),
        projectStartDate: dateCtrl.text.trim(),
        projectDescription: descCtrl.text.trim(),
        isArchived: existing?.isArchived ?? false,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );
      await context.read<AppProvider>().saveProject(model);
    }
  }

  Future<void> _confirmDelete(BuildContext context, ProjectModel proj) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Project?'),
        content: Text(
            'This will permanently delete "${proj.projectNumber} - ${proj.projectName}" and all its isolated materials, NDT joints, and photo records.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.statusReject),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<AppProvider>().deleteProject(proj.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final list = p.projects.where((proj) {
      if (!_showArchived && proj.isArchived) return false;
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return proj.projectName.toLowerCase().contains(q) ||
          proj.projectNumber.toLowerCase().contains(q) ||
          proj.clientOwner.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Project Management',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navyBlue)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 220,
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Search projects...',
                        prefixIcon: Icon(Icons.search, size: 18),
                      ),
                      onChanged: (v) => setState(() => _search = v.trim()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Archived'),
                    selected: _showArchived,
                    onSelected: (v) => setState(() => _showArchived = v),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: () => _showProjectDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Create Project'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text(
                        'No projects available. Click "Create Project" to start.'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (ctx, i) {
                      final proj = list[i];
                      final isActive = p.activeProject?.id == proj.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Icon(
                            proj.isArchived
                                ? Icons.archive
                                : Icons.folder_special,
                            color: isActive
                                ? AppTheme.statusAccept
                                : AppTheme.navyBlue,
                          ),
                          title: Text(
                              '${proj.projectNumber} — ${proj.projectName}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(
                            'Client: ${proj.clientOwner} | Contractor: ${proj.contractor} | Location: ${proj.projectLocation}\nStart: ${proj.projectStartDate}',
                          ),
                          isThreeLine: true,
                          trailing: Wrap(
                            spacing: 4,
                            children: [
                              if (!isActive)
                                OutlinedButton(
                                  onPressed: () => p.selectProject(proj),
                                  child: const Text('Open'),
                                )
                              else
                                ElevatedButton(
                                  onPressed: () { p.setNavIndex(1); Navigator.of(context).popUntil((r) => r.isFirst); },
                                  child: const Text('Add Inspection'),
                                ),
                              PopupMenuButton<String>(
                                onSelected: (val) async {
                                  if (val == 'edit') {
                                    await _showProjectDialog(context,
                                        existing: proj);
                                  } else if (val == 'duplicate') {
                                    await p.duplicateProject(proj);
                                  } else if (val == 'archive') {
                                    await p.saveProject(proj.copyWith(
                                        isArchived: !proj.isArchived,
                                        updatedAt: IdGenerator.nowIso()));
                                  } else if (val == 'delete') {
                                    await _confirmDelete(context, proj);
                                  }
                                },
                                itemBuilder: (_) => [
                                  const PopupMenuItem(
                                      value: 'edit', child: Text('Edit')),
                                  const PopupMenuItem(
                                      value: 'duplicate',
                                      child: Text('Duplicate')),
                                  PopupMenuItem(
                                    value: 'archive',
                                    child: Text(proj.isArchived
                                        ? 'Unarchive'
                                        : 'Archive'),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
