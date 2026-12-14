import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'backup_restore_screen.dart';
import 'document_management_screen.dart';
import 'material_certificate_screen.dart';
import 'project_management_screen.dart';
import 'report_generator_screen.dart';
import 'settings_screen.dart';

class MoreMenuScreen extends StatelessWidget {
  const MoreMenuScreen({super.key});

  void _openSubScreen(BuildContext context, String title, Widget child) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Laporan & Alat Tambahan',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.navyBlue,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              _menuTile(
                context,
                icon: Icons.picture_as_pdf_outlined,
                color: AppTheme.statusReject,
                title: 'Export Laporan (PDF / Excel / Word)',
                subtitle: 'Buat & unduh laporan inspeksi lengkap dengan foto',
                onTap: () => _openSubScreen(
                  context,
                  'Export Laporan',
                  const ReportGeneratorScreen(),
                ),
              ),
              const Divider(height: 1),
              _menuTile(
                context,
                icon: Icons.verified_outlined,
                color: AppTheme.statusAccept,
                title: 'Material Certificate (MTC)',
                subtitle: 'Kelola & verifikasi sertifikat material / Heat No.',
                onTap: () => _openSubScreen(
                  context,
                  'Material Certificate (MTC)',
                  const MaterialCertificateScreen(),
                ),
              ),
              const Divider(height: 1),
              _menuTile(
                context,
                icon: Icons.folder_special_outlined,
                color: AppTheme.navyBlue,
                title: 'Manajemen Project',
                subtitle: 'Tambah, pilih, atau edit project QA/QC aktif',
                onTap: () => _openSubScreen(
                  context,
                  'Manajemen Project',
                  const ProjectManagementScreen(),
                ),
              ),
              const Divider(height: 1),
              _menuTile(
                context,
                icon: Icons.snippet_folder_outlined,
                color: AppTheme.navyLight,
                title: 'Dokumen & File Project',
                subtitle: 'Lihat folder foto, laporan, dan dokumen tersimpan',
                onTap: () => _openSubScreen(
                  context,
                  'Dokumen Project',
                  const DocumentManagementScreen(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _menuTile(
                context,
                icon: Icons.backup_outlined,
                color: AppTheme.statusInProgress,
                title: 'Backup & Restore Data',
                subtitle: 'Cadangkan atau pulihkan database & foto (.zip)',
                onTap: () => _openSubScreen(
                  context,
                  'Backup & Restore',
                  const BackupRestoreScreen(),
                ),
              ),
              const Divider(height: 1),
              _menuTile(
                context,
                icon: Icons.settings_outlined,
                color: AppTheme.textMuted,
                title: 'Pengaturan & Profil Inspector',
                subtitle: 'Nama inspector, perusahaan, tanda tangan default',
                onTap: () => _openSubScreen(
                  context,
                  'Pengaturan',
                  const SettingsScreen(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menuTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.12),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle,
          style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted),
      onTap: onTap,
    );
  }
}
