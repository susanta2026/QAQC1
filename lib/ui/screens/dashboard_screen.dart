import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import 'project_management_screen.dart';
import 'report_generator_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openProjectManager(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Manajemen Project')),
          body: const ProjectManagementScreen(),
        ),
      ),
    );
  }

  void _openReportGenerator(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Export Laporan')),
          body: const ReportGeneratorScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    final active = p.activeProject;

    final totalMat = p.projectMaterials.length;
    final doneMat =
        p.projectMaterials.where((m) => m.inspectionStatus == 'Accept').length;
    final matProgress = totalMat == 0 ? 0.0 : doneMat / totalMat;

    final projectJoints = p.projectNdtInspections
        .expand((ndt) => p.ndtJointsMap[ndt.id] ?? [])
        .toList();
    final totalJoints = projectJoints.length;
    final doneJoints =
        projectJoints.where((j) => j.inspectionStatus == 'Accept').length;
    final ndtProgress = totalJoints == 0 ? 0.0 : doneJoints / totalJoints;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Active Project Banner
        Card(
          color: AppTheme.navyBlue,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: active == null
                ? Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Belum Ada Project Aktif',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Buat atau pilih project untuk mulai inspeksi.',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.navyBlue,
                        ),
                        onPressed: () => _openProjectManager(context),
                        child: const Text('Buat Project'),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.folder_open,
                              color: Colors.white70, size: 18),
                          const SizedBox(width: 6),
                          const Text(
                            'PROJECT AKTIF',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const Spacer(),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                            ),
                            onPressed: () => _openProjectManager(context),
                            icon: const Icon(Icons.swap_horiz, size: 16),
                            label: const Text('Ganti Project',
                                style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${active.projectNumber} - ${active.projectName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Client: ${active.clientOwner.isEmpty ? '-' : active.clientOwner} • Lokasi: ${active.projectLocation.isEmpty ? '-' : active.projectLocation}',
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12.5),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 16),

        // 2 Main Menu Cards
        const Text(
          'Menu Inspeksi Utama',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.navyBlue,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _mainActionCard(
                title: 'Inspeksi Material',
                subtitle: '$doneMat / $totalMat selesai',
                icon: Icons.inventory_2,
                color: AppTheme.navyBlue,
                progress: matProgress,
                onTap: () => p.setNavIndex(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _mainActionCard(
                title: 'NDT PT',
                subtitle: '$doneJoints / $totalJoints joint selesai',
                icon: Icons.science,
                color: AppTheme.statusInProgress,
                progress: ndtProgress,
                onTap: () => p.setNavIndex(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Quick Export Button
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppTheme.statusReject.withOpacity(0.12),
              child: const Icon(Icons.picture_as_pdf,
                  color: AppTheme.statusReject),
            ),
            title: const Text('Export Laporan (PDF / Excel / Word)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            subtitle: const Text(
                'Cetak laporan material atau NDT PT lengkap dengan foto',
                style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openReportGenerator(context),
          ),
        ),
        const SizedBox(height: 16),

        // Compact Status Summary
        const Text(
          'Ringkasan Status Semua Project',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppTheme.navyBlue,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _miniStatCard(
                  'Accept', '${p.completedInspections}', AppTheme.statusAccept),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniStatCard(
                  'Pending', '${p.pendingInspections}', AppTheme.statusPending),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniStatCard(
                  'Hold', '${p.holdInspections}', AppTheme.statusHold),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _miniStatCard(
                  'Reject', '${p.rejectedInspections}', AppTheme.statusReject),
            ),
          ],
        ),
      ],
    );
  }

  Widget _mainActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required double progress,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: color.withOpacity(0.12),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style:
                    const TextStyle(fontSize: 12, color: AppTheme.textMuted),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  color: color,
                  backgroundColor: AppTheme.borderGray,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _miniStatCard(String label, String count, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
