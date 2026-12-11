import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../widgets/status_badge.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final filteredProjects = p.projects.where((proj) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return proj.projectName.toLowerCase().contains(q) ||
          proj.projectNumber.toLowerCase().contains(q) ||
          proj.clientOwner.toLowerCase().contains(q);
    }).toList();

    final totalMat = p.projectMaterials.length;
    final doneMat = p.projectMaterials
        .where((m) => m.inspectionStatus == 'Accept')
        .length;
    final matProgress = totalMat == 0 ? 0.0 : doneMat / totalMat;

    final totalJoints = p.allJoints.length;
    final doneJoints =
        p.allJoints.where((j) => j.inspectionStatus == 'Accept').length;
    final ndtProgress = totalJoints == 0 ? 0.0 : doneJoints / totalJoints;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'QA/QC Operations Dashboard',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navyBlue),
                ),
              ),
              SizedBox(
                width: 260,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search project, client...',
                    prefixIcon: Icon(Icons.search, size: 18),
                  ),
                  onChanged: (v) => setState(() => _search = v.trim()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _kpiCard('Total Project', '${p.totalProjects}', Icons.folder,
                  AppTheme.navyBlue),
              _kpiCard('Total Material', '${p.totalMaterials}',
                  Icons.inventory_2, AppTheme.navyLight),
              _kpiCard('Material Inspected', '${p.totalMaterialsInspected}',
                  Icons.fact_check, AppTheme.statusInProgress),
              _kpiCard('Total NDT Inspection', '${p.totalNdtInspections}',
                  Icons.science, AppTheme.navyBlue),
              _kpiCard('Total Joint', '${p.totalJoints}',
                  Icons.precision_manufacturing, AppTheme.navyLight),
              _kpiCard('Pending Inspection', '${p.pendingInspections}',
                  Icons.hourglass_empty, AppTheme.statusPending),
              _kpiCard('Completed (Accept)', '${p.completedInspections}',
                  Icons.check_circle, AppTheme.statusAccept),
              _kpiCard('Hold Inspection', '${p.holdInspections}',
                  Icons.pause_circle, AppTheme.statusHold),
              _kpiCard('Rejected Inspection', '${p.rejectedInspections}',
                  Icons.cancel, AppTheme.statusReject),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Active Project Material Progress',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: matProgress,
                          minHeight: 10,
                          color: AppTheme.statusAccept,
                          backgroundColor: AppTheme.borderGray,
                        ),
                        const SizedBox(height: 6),
                        Text(
                            '$doneMat / $totalMat materials accepted (${(matProgress * 100).toStringAsFixed(0)}%)',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Overall NDT Joint Progress',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: ndtProgress,
                          minHeight: 10,
                          color: AppTheme.statusInProgress,
                          backgroundColor: AppTheme.borderGray,
                        ),
                        const SizedBox(height: 6),
                        Text(
                            '$doneJoints / $totalJoints joints accepted (${(ndtProgress * 100).toStringAsFixed(0)}%)',
                            style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text('Projects',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (filteredProjects.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('No projects found.'),
                subtitle: const Text(
                    'Go to Project Management to create your first QA/QC project.'),
                trailing: ElevatedButton(
                  onPressed: () => p.setNavIndex(1),
                  child: const Text('Create Project'),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: filteredProjects.take(5).map((proj) {
                  final isCurrent = p.activeProject?.id == proj.id;
                  return ListTile(
                    leading: Icon(
                      Icons.folder,
                      color: isCurrent ? AppTheme.statusAccept : AppTheme.navyBlue,
                    ),
                    title: Text('${proj.projectNumber} - ${proj.projectName}',
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        'Client: ${proj.clientOwner} • Location: ${proj.projectLocation}'),
                    trailing: isCurrent
                        ? const StatusBadge(status: 'Accept')
                        : TextButton(
                            onPressed: () => p.selectProject(proj),
                            child: const Text('Open'),
                          ),
                  );
                }).toList(),
              ),
            ),
          const SizedBox(height: 20),
          const Text('Recent Inspection Activity',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: p.recentHistory.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No recent inspection activities recorded yet.'),
                  )
                : Column(
                    children: p.recentHistory.take(8).map((h) {
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.history, size: 18),
                        title: Text('${h.entityType} • ${h.action}: ${h.summary}'),
                        subtitle: Text(
                            'By ${h.performedBy} • ${h.timestamp.substring(0, 19).replaceAll('T', ' ')}'),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color) {
    return SizedBox(
      width: 190,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.12),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value,
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: color)),
                    Text(title,
                        style: const TextStyle(
                            fontSize: 11.5, color: AppTheme.textMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
