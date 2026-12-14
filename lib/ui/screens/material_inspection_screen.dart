import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/material_model.dart';
import '../../providers/app_provider.dart';
import '../widgets/quick_export_button.dart';
import '../widgets/status_badge.dart';
import 'ai_material_generator_screen.dart';
import 'material_detail_screen.dart';
import 'project_management_screen.dart';

class MaterialInspectionScreen extends StatefulWidget {
  const MaterialInspectionScreen({super.key});

  @override
  State<MaterialInspectionScreen> createState() =>
      _MaterialInspectionScreenState();
}

class _MaterialInspectionScreenState extends State<MaterialInspectionScreen> {
  String _viewMode = 'card'; // 'card', 'table', 'detail'
  bool _initializedMode = false;
  String _search = '';
  String _statusFilter = 'All';
  int _selectedDetailIndex = 0;
  final Set<String> _selectedRowIds = {};
  MaterialItem? _clipboardMaterial;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedMode) {
      _initializedMode = true;
      final width = MediaQuery.of(context).size.width;
      _viewMode = width >= 900 ? 'table' : 'card';
    }
  }

  Future<void> _handlePhotoCellAction(
      MaterialItem item, String category, String action) async {
    final p = context.read<AppProvider>();
    if (action == 'camera') {
      final img = await ImagePicker()
          .pickImage(source: ImageSource.camera, imageQuality: 100);
      if (img != null) {
        await p.addMaterialPhoto(
            material: item, category: category, sourcePath: img.path);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Foto disimpan & ditambahkan ke Galeri (Q-Inspect)')),
          );
        }
      }
    } else if (action == 'gallery') {
      final img = await ImagePicker()
          .pickImage(source: ImageSource.gallery, imageQuality: 100);
      if (img != null) {
        await p.addMaterialPhoto(
            material: item, category: category, sourcePath: img.path);
      }
    } else if (action == 'file') {
      final res = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (res != null && res.files.single.path != null) {
        await p.addMaterialPhoto(
            material: item,
            category: category,
            sourcePath: res.files.single.path!);
      }
    } else if (action == 'preview') {
      final photos = (p.materialPhotosMap[item.id] ?? [])
          .where((ph) => ph.category == category)
          .toList();
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('${item.materialCode} - $category'),
          content: SizedBox(
            width: 420,
            child: photos.isEmpty
                ? const Text('Belum ada foto di kategori ini.')
                : SingleChildScrollView(
                    child: Column(
                      children: photos.map((ph) {
                        return ListTile(
                          leading: File(ph.filePath).existsSync() &&
                                  !ph.filePath.toLowerCase().endsWith('.pdf')
                              ? Image.file(File(ph.filePath),
                                  width: 48, height: 48, fit: BoxFit.cover)
                              : const Icon(Icons.insert_drive_file),
                          title: Text(ph.caption.isEmpty
                              ? ph.fileName
                              : ph.caption),
                          subtitle: Text(ph.timestamp),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await p.deleteMaterialPhoto(ph);
                              if (ctx.mounted) Navigator.pop(ctx);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup')),
          ],
        ),
      );
    }
  }

  Widget _photoChip(
      MaterialItem item, String category, String shortLabel, AppProvider p) {
    final photos = (p.materialPhotosMap[item.id] ?? [])
        .where((ph) => ph.category == category)
        .toList();
    final hasPhoto = photos.isNotEmpty;

    return PopupMenuButton<String>(
      tooltip: '$category Photo',
      onSelected: (action) => _handlePhotoCellAction(item, category, action),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'camera', child: Text('Ambil Foto (Kamera)')),
        PopupMenuItem(value: 'gallery', child: Text('Pilih dari Galeri')),
        PopupMenuItem(value: 'file', child: Text('Upload File')),
        PopupMenuItem(value: 'preview', child: Text('Lihat / Hapus Foto')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: hasPhoto
              ? AppTheme.statusAccept.withOpacity(0.08)
              : AppTheme.lightGray,
          border: Border.all(
              color: hasPhoto ? AppTheme.statusAccept : AppTheme.borderGray),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasPhoto ? Icons.check_circle : Icons.add_a_photo_outlined,
              size: 14,
              color: hasPhoto ? AppTheme.statusAccept : AppTheme.textMuted,
            ),
            const SizedBox(width: 4),
            Text(
              '$shortLabel (${photos.length})',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: hasPhoto ? AppTheme.statusAccept : AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    if (p.activeProject == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.folder_off_outlined,
                  size: 48, color: AppTheme.textMuted),
              const SizedBox(height: 12),
              const Text(
                'Pilih atau buat Project terlebih dahulu.',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Scaffold(
                        appBar: AppBar(title: const Text('Manajemen Project')),
                        body: const ProjectManagementScreen(),
                      ),
                    ),
                  );
                },
                child: const Text('Buka Manajemen Project'),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = p.projectMaterials.where((m) {
      if (_statusFilter != 'All' && m.inspectionStatus != _statusFilter) {
        return false;
      }
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return m.materialCode.toLowerCase().contains(q) ||
          m.materialDescription.toLowerCase().contains(q) ||
          m.heatNumberActual.toLowerCase().contains(q) ||
          m.heatNumberDoc.toLowerCase().contains(q) ||
          m.certificateNumber.toLowerCase().contains(q) ||
          m.itemNumber.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Clean Header Row
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Inspeksi Material',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.navyBlue,
                  ),
                ),
              ),
              const QuickExportButton(reportType: 'MATERIAL'),
              const SizedBox(width: 6),
              IconButton(
                tooltip: 'Import Daftar Material (OCR)',
                icon: const Icon(Icons.document_scanner_outlined,
                    color: AppTheme.navyBlue),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AiMaterialGeneratorScreen()),
                ),
              ),
              const SizedBox(width: 4),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: () async {
                  await p.createMaterial(description: 'New Material Item');
                },
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Search + Filter Row
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Cari kode, deskripsi, heat no...',
                    prefixIcon: Icon(Icons.search, size: 18),
                  ),
                  onChanged: (v) => setState(() => _search = v.trim()),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: AppTheme.borderGray),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _statusFilter,
                    items: ['All', ...AppConstants.materialStatuses]
                        .map((s) => DropdownMenuItem(
                            value: s,
                            child: Text(s, style: const TextStyle(fontSize: 13))))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _statusFilter = v ?? 'All'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // View Mode Selector + Bulk Actions
          Row(
            children: [
              SegmentedButton<String>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  padding: WidgetStateProperty.all(
                      const EdgeInsets.symmetric(horizontal: 10)),
                ),
                segments: const [
                  ButtonSegment(
                      value: 'card',
                      icon: Icon(Icons.view_agenda_outlined, size: 16),
                      label: Text('Kartu', style: TextStyle(fontSize: 12))),
                  ButtonSegment(
                      value: 'table',
                      icon: Icon(Icons.table_chart_outlined, size: 16),
                      label: Text('Tabel', style: TextStyle(fontSize: 12))),
                  ButtonSegment(
                      value: 'detail',
                      icon: Icon(Icons.article_outlined, size: 16),
                      label: Text('Detail', style: TextStyle(fontSize: 12))),
                ],
                selected: {_viewMode},
                onSelectionChanged: (s) => setState(() => _viewMode = s.first),
              ),
              const Spacer(),
              if (_selectedRowIds.isNotEmpty)
                IconButton(
                  tooltip: 'Hapus (${_selectedRowIds.length})',
                  icon: const Icon(Icons.delete_sweep, color: Colors.red),
                  onPressed: () async {
                    for (final id in _selectedRowIds.toList()) {
                      await p.deleteMaterial(id);
                    }
                    setState(() => _selectedRowIds.clear());
                  },
                ),
              if (_clipboardMaterial != null)
                IconButton(
                  tooltip: 'Tempel Baris',
                  icon: const Icon(Icons.paste, color: AppTheme.navyBlue),
                  onPressed: () async {
                    await p.duplicateMaterial(_clipboardMaterial!);
                  },
                ),
            ],
          ),
          const SizedBox(height: 10),

          // Main Content
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada material.\nTekan "+ Tambah" atau ikon OCR di kanan atas.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                : _viewMode == 'card'
                    ? _buildCardListView(filtered, p)
                    : _viewMode == 'table'
                        ? _buildSpreadsheetView(filtered, p)
                        : MaterialDetailView(
                            materials: filtered,
                            initialIndex:
                                _selectedDetailIndex >= filtered.length
                                    ? 0
                                    : _selectedDetailIndex,
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardListView(List<MaterialItem> items, AppProvider p) {
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final m = items[i];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              _selectedDetailIndex = i;
              _viewMode = 'detail';
            }),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        m.materialCode,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.navyBlue,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (m.itemNumber.isNotEmpty)
                        Text(
                          '• Item ${m.itemNumber}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.textMuted),
                        ),
                      const Spacer(),
                      StatusBadge(status: m.inspectionStatus),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    m.materialDescription.isEmpty
                        ? '(Tanpa Deskripsi)'
                        : m.materialDescription,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Grade: ${m.materialGrade.isEmpty ? '-' : m.materialGrade} • Size: ${m.sizeDimension.isEmpty ? '-' : m.sizeDimension} • Qty: ${m.actualQuantity}/${m.documentQuantity} ${m.unit}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Heat: ${m.heatNumberActual.isEmpty ? '-' : m.heatNumberActual} • Cert: ${m.certificateNumber.isEmpty ? '-' : m.certificateNumber}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _photoChip(m, AppConstants.photoCatQuantity, 'Qty', p),
                      _photoChip(
                          m, AppConstants.photoCatPhysical, 'Fisik', p),
                      _photoChip(
                          m, AppConstants.photoCatHeatNumber, 'Heat', p),
                      _photoChip(
                          m, AppConstants.photoCatCertificate, 'MTC', p),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.navyBlue,
                          side: const BorderSide(color: AppTheme.navyBlue),
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                        onPressed: () => setState(() {
                          _selectedDetailIndex = i;
                          _viewMode = 'detail';
                        }),
                        icon: const Icon(Icons.edit_outlined, size: 16),
                        label: const Text('Edit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSpreadsheetView(List<MaterialItem> items, AppProvider p) {
    return Card(
      child: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            child: DataTable(
              columnSpacing: 14,
              showCheckboxColumn: true,
              columns: const [
                DataColumn(label: Text('No.')),
                DataColumn(label: Text('Material ID')),
                DataColumn(label: Text('Item No')),
                DataColumn(label: Text('Material Description')),
                DataColumn(label: Text('Grade')),
                DataColumn(label: Text('Specification')),
                DataColumn(label: Text('Size')),
                DataColumn(label: Text('Doc Qty')),
                DataColumn(label: Text('Actual Qty')),
                DataColumn(label: Text('Unit')),
                DataColumn(label: Text('Heat Number')),
                DataColumn(label: Text('Certificate No')),
                DataColumn(label: Text('Qty Photo')),
                DataColumn(label: Text('Physical Photo')),
                DataColumn(label: Text('Heat Photo')),
                DataColumn(label: Text('MTC')),
                DataColumn(label: Text('Status')),
                DataColumn(label: Text('Remarks')),
                DataColumn(label: Text('Actions')),
              ],
              rows: List.generate(items.length, (i) {
                final m = items[i];
                return DataRow(
                  selected: _selectedRowIds.contains(m.id),
                  onSelectChanged: (sel) {
                    setState(() {
                      if (sel == true) {
                        _selectedRowIds.add(m.id);
                      } else {
                        _selectedRowIds.remove(m.id);
                      }
                    });
                  },
                  cells: [
                    DataCell(Text('${i + 1}')),
                    DataCell(
                      InkWell(
                        onTap: () => setState(() {
                          _selectedDetailIndex = i;
                          _viewMode = 'detail';
                        }),
                        child: Text(m.materialCode,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.navyBlue,
                                decoration: TextDecoration.underline)),
                      ),
                    ),
                    DataCell(_inlineText(m.itemNumber,
                        (v) => p.saveMaterial(m.copyWith(itemNumber: v)))),
                    DataCell(_inlineText(
                        m.materialDescription,
                        (v) =>
                            p.saveMaterial(m.copyWith(materialDescription: v)),
                        width: 180)),
                    DataCell(_inlineText(m.materialGrade,
                        (v) => p.saveMaterial(m.copyWith(materialGrade: v)))),
                    DataCell(_inlineText(
                        m.materialSpecification,
                        (v) => p.saveMaterial(
                            m.copyWith(materialSpecification: v)))),
                    DataCell(_inlineText(m.sizeDimension,
                        (v) => p.saveMaterial(m.copyWith(sizeDimension: v)))),
                    DataCell(_inlineText(
                        '${m.documentQuantity}',
                        (v) => p.saveMaterial(m.copyWith(
                            documentQuantity: double.tryParse(v) ?? 0)),
                        width: 65,
                        numeric: true)),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _inlineText(
                            '${m.actualQuantity}',
                            (v) => p.saveMaterial(m.copyWith(
                                actualQuantity: double.tryParse(v) ?? 0)),
                            width: 65,
                            numeric: true),
                        if (m.hasQuantityMismatch)
                          const Tooltip(
                            message: 'Quantity differs from document!',
                            child: Icon(Icons.warning_amber,
                                color: AppTheme.statusHold, size: 16),
                          ),
                      ],
                    )),
                    DataCell(_inlineText(m.unit,
                        (v) => p.saveMaterial(m.copyWith(unit: v)),
                        width: 55)),
                    DataCell(_inlineText(
                        m.heatNumberActual,
                        (v) =>
                            p.saveMaterial(m.copyWith(heatNumberActual: v)))),
                    DataCell(_inlineText(
                        m.certificateNumber,
                        (v) =>
                            p.saveMaterial(m.copyWith(certificateNumber: v)))),
                    DataCell(
                        _photoChip(m, AppConstants.photoCatQuantity, 'Qty', p)),
                    DataCell(_photoChip(
                        m, AppConstants.photoCatPhysical, 'Fisik', p)),
                    DataCell(_photoChip(
                        m, AppConstants.photoCatHeatNumber, 'Heat', p)),
                    DataCell(_photoChip(
                        m, AppConstants.photoCatCertificate, 'MTC', p)),
                    DataCell(
                      DropdownButton<String>(
                        value: AppConstants.materialStatuses
                                .contains(m.inspectionStatus)
                            ? m.inspectionStatus
                            : AppConstants.statusPending,
                        underline: const SizedBox(),
                        items: AppConstants.materialStatuses
                            .map((s) => DropdownMenuItem(
                                value: s, child: StatusBadge(status: s)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            p.saveMaterial(m.copyWith(inspectionStatus: v));
                          }
                        },
                      ),
                    ),
                    DataCell(_inlineText(m.remarks,
                        (v) => p.saveMaterial(m.copyWith(remarks: v)),
                        width: 150)),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Copy Row',
                          icon: const Icon(Icons.copy, size: 17),
                          onPressed: () =>
                              setState(() => _clipboardMaterial = m),
                        ),
                        IconButton(
                          tooltip: 'Open Detail View',
                          icon: const Icon(Icons.open_in_new, size: 17),
                          onPressed: () => setState(() {
                            _selectedDetailIndex = i;
                            _viewMode = 'detail';
                          }),
                        ),
                      ],
                    )),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inlineText(
    String value,
    ValueChanged<String> onCommit, {
    double width = 110,
    bool numeric = false,
  }) {
    return SizedBox(
      width: width,
      child: TextFormField(
        key: ValueKey('$value-${width.toInt()}'),
        initialValue: value,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontSize: 13),
        decoration: const InputDecoration(
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        ),
        onFieldSubmitted: onCommit,
        onEditingComplete: () {},
      ),
    );
  }
}
