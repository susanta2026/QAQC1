import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import 'dashboard_screen.dart';
import 'material_inspection_screen.dart';
import 'more_menu_screen.dart';
import 'ndt_inspection_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<({String label, IconData icon, IconData selectedIcon})>
      _navItems = [
    (
      label: 'Beranda',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
    ),
    (
      label: 'Inspeksi Material',
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
    ),
    (
      label: 'NDT PT',
      icon: Icons.science_outlined,
      selectedIcon: Icons.science,
    ),
    (
      label: 'Lainnya',
      icon: Icons.apps_outlined,
      selectedIcon: Icons.apps,
    ),
  ];

  Widget _buildBody(int index) {
    switch (index) {
      case 0:
        return const DashboardScreen();
      case 1:
        return const MaterialInspectionScreen();
      case 2:
        return const NdtInspectionScreen();
      case 3:
        return const MoreMenuScreen();
      default:
        return const DashboardScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isWide = MediaQuery.of(context).size.width >= 900;
    final activeProj = provider.activeProject;
    final currentIndex =
        provider.selectedNavIndex.clamp(0, _navItems.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.verified_user, size: 22),
            const SizedBox(width: 8),
            const Text('Q-Inspect',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(width: 10),
            if (activeProj != null)
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${activeProj.projectNumber} • ${activeProj.projectName}',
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
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: currentIndex,
              extended: MediaQuery.of(context).size.width >= 1200,
              backgroundColor: Colors.white,
              onDestinationSelected: provider.setNavIndex,
              destinations: _navItems
                  .map((e) => NavigationRailDestination(
                        icon: Icon(e.icon),
                        selectedIcon: Icon(e.selectedIcon),
                        label: Text(e.label),
                      ))
                  .toList(),
            ),
          if (isWide) const VerticalDivider(width: 1),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildBody(currentIndex),
          ),
        ],
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: provider.setNavIndex,
              destinations: _navItems
                  .map((e) => NavigationDestination(
                        icon: Icon(e.icon),
                        selectedIcon: Icon(e.selectedIcon),
                        label: e.label,
                      ))
                  .toList(),
            ),
    );
  }
}
