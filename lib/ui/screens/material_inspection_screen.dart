import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/material_model.dart';
import '../../providers/app_provider.dart';
import '../widgets/status_badge.dart';
import 'ai_material_generator_screen.dart';
import 'material_detail_screen.dart';

class MaterialInspectionScreen extends StatefulWidget {
  const MaterialInspectionScreen({super.key});

  @override
  State<MaterialInspectionScreen> createState() =>
      _MaterialInspectionScreenState();
}

class _MaterialInspectionScreenState extends State<MaterialInspectionScreen> {
  bool _isSpreadsheetMode = true;
  String _search = '';
  String _statusFilter = 'All';
  int _selectedDetailIndex = 0;
  final Set<String> _selectedRowIds = {};
  MaterialItem? _clipboardMaterial;

  Future<void> _handlePhotoCellAction(
      MaterialItem item, String category, String action) async {
    final p = context.read<AppProvider>();
    if (action == 'camera') {
      final img = await ImagePicker()
          .pickImage(source: ImageSource.camera, imageQuality: 100);
      if (img != null) {
        await p.addMaterialPhoto(
            material: item, category: category, sourcePath: img.path);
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
          title: Text('${item.materialCode} - $category Photos'),
          content: SizedBox(
            width: 420,
            child: photos.isEmpty
                ? const Text('No photos in this category yet.')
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
                child: const Text('Close')),
          ],
        ),
      );
    }
  }

  Widget _photoCell(MaterialItem item, String category, AppProvider p) {
    final photos = (p.materialPhotosMap[item.id] ?? [])
        .where((ph) => ph.category == category)
        .toList();
    return PopupMenuButton<String>(
      tooltip: '$category Photo Actions',
      onSelected: (action) => _handlePhotoCellAction(item, category, action),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'camera', child: Text('Take Photo (Camera)')),
        PopupMenuItem(value: 'gallery', child: Text('Upload from Gallery')),
        PopupMenuItem(value: 'file', child: Text('Upload File')),
        PopupMenuItem(value: 'preview', child: Text('Preview / Manage')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(
              color: photos.isEmpty ? AppTheme.statusHold : AppTheme.statusAccept),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (photos.isNotEmpty &&
                File(photos.first.filePath).existsSync() &&
                !photos.first.filePath.toLowerCase().endsWith('.pdf'))
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(File(photos.first.filePath),
                    width: 28, height: 28, fit: BoxFit.cover),
              )
            else
              Icon(
                photos.isEmpty ? Icons.add_a_photo : Icons.photo,
                size: 18,
                color: photos.isEmpty ? AppTheme.statusHold : AppTheme.statusAccept,
              ),
            const SizedBox(width: 4),
            Text('${photos.length}', style: const TextStyle(fontSize: 12)),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Please select or create a Project first.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => p.setNavIndex(1),
              child: const Text('Go to Project Management'),
            ),
          ],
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const Text('Material Inspection',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navyBlue)),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                          value: true,
                          icon: Icon(Icons.table_chart, size: 16),
                          label: Text('Spreadsheet View')),
                      ButtonSegment(
                          value: false,
                          icon: Icon(Icons.article_outlined, size: 16),
                          label: Text('Detail Material View')),
                    ],
                    selected: {_isSpreadsheetMode},
                    onSelectionChanged: (s) =>
                        setState(() => _isSpreadsheetMode = s.first),
                  ),
                  ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AiMaterialGeneratorScreen()),
                    ),
                    icon: const Icon(Icons.document_scanner, size: 18),
                    label: const Text('AI Material List (OCR)'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () async {
                      await p.createMaterial(description: 'New Material Item');
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Row'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 260,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search ID, description, heat, cert...',
                    prefixIcon: Icon(Icons.search, size: 18),
                  ),
                  onChanged: (v) => setState(() => _search = v.trim()),
                ),
              ),
              DropdownButton<String>(
                value: _statusFilter,
                items: ['All', ...AppConstants.materialStatuses]
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _statusFilter = v ?? 'All'),
              ),
              if (_selectedRowIds.isNotEmpty)
                OutlinedButton.icon(
                  icon: const Icon(Icons.delete_sweep, color: Colors.red),
                  label: Text('Delete (${_selectedRowIds.length})'),
                  onPressed: () async {
                    for (final id in _selectedRowIds.toList()) {
                      await p.deleteMaterial(id);
                    }
                    setState(() => _selectedRowIds.clear());
                  },
                ),
              if (_clipboardMaterial != null)
                OutlinedButton.icon(
                  icon: const Icon(Icons.paste),
                  label: const Text('Paste Copied Row'),
                  onPressed: () async {
                    await p.duplicateMaterial(_clipboardMaterial!);
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                        'No materials in this project. Use "AI Material List (OCR)" or "Add Row".'))
                : _isSpreadsheetMode
                    ? _buildSpreadsheetView(filtered, p)
                    : MaterialDetailView(
                        materials: filtered,
                        initialIndex: _selectedDetailIndex >= filtered.length
                            ? 0
                            : _selectedDetailIndex,
                      ),
          ),
        ],
      ),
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
                          _isSpreadsheetMode = false;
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
                    DataCell(_photoCell(m, AppConstants.photoCatQuantity, p)),
                    DataCell(_photoCell(m, AppConstants.photoCatPhysical, p)),
                    DataCell(_photoCell(m, AppConstants.photoCatHeatNumber, p)),
                    DataCell(_photoCell(m, AppConstants.photoCatCertificate, p)),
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
                    DataCell(_inlineText(
                        m.remarks, (v) => p.saveMaterial(m.copyWith(remarks: v)),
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
                            _isSpreadsheetMode = false;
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
