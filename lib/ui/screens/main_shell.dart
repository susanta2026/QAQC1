import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import 'backup_restore_screen.dart';
import 'dashboard_screen.dart';
import 'document_management_screen.dart';
import 'material_certificate_screen.dart';
import 'material_inspection_screen.dart';
import 'ndt_inspection_screen.dart';
import 'project_management_screen.dart';
import 'report_generator_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<({String label, IconData icon})> _navItems = [
    (label: 'Dashboard', icon: Icons.dashboard_outlined),
    (label: 'Project Management', icon: Icons.folder_special_outlined),
    (label: 'Material Inspection', icon: Icons.inventory_2_outlined),
    (label: 'NDT Inspection', icon: Icons.science_outlined),
    (label: 'Material Certificate', icon: Icons.verified_outlined),
    (label: 'Document Management', icon: Icons.snippet_folder_outlined),
    (label: 'Report Generator', icon: Icons.picture_as_pdf_outlined),
    (label: 'Backup & Restore', icon: Icons.backup_outlined),
    (label: 'Settings', icon: Icons.settings_outlined),
  ];

  Widget _buildBody(int index) {
    switch (index) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const ProjectManagementScreen();
      case 2:
        return const MaterialInspectionScreen();
      case 3:
        return const NdtInspectionScreen();
      case 4:
        return const MaterialCertificateScreen();
      case 5:
        return const DocumentManagementScreen();
      case 6:
        return const ReportGeneratorScreen();
      case 7:
        return const BackupRestoreScreen();
      case 8:
        return const SettingsScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isWide = MediaQuery.of(context).size.width >= 900;
    final activeProj = provider.activeProject;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.verified_user, size: 22),
            const SizedBox(width: 8),
            const Text('Q-Inspect',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            if (activeProj != null)
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Project: ${activeProj.projectNumber} - ${activeProj.projectName}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh Data',
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.refreshActiveProjectData(),
          ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: const BoxDecoration(color: AppTheme.navyBlue),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text('Q-Inspect',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(
                          activeProj != null
                              ? '${activeProj.projectNumber} • ${activeProj.projectName}'
                              : 'No Active Project',
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  for (int i = 0; i < _navItems.length; i++)
                    ListTile(
                      leading: Icon(_navItems[i].icon),
                      title: Text(_navItems[i].label),
                      selected: provider.selectedNavIndex == i,
                      selectedTileColor: AppTheme.navyBlue.withOpacity(0.08),
                      onTap: () {
                        provider.setNavIndex(i);
                        Navigator.pop(context);
                      },
                    ),
                ],
              ),
            ),
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: provider.selectedNavIndex,
              extended: MediaQuery.of(context).size.width >= 1200,
              backgroundColor: Colors.white,
              onDestinationSelected: provider.setNavIndex,
              destinations: _navItems
                  .map((e) => NavigationRailDestination(
                        icon: Icon(e.icon),
                        label: Text(e.label),
                      ))
                  .toList(),
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildBody(provider.selectedNavIndex),
          ),
        ],
      ),
    );
  }
}
