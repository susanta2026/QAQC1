import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../services/ocr_service.dart';
import '../../services/storage_service.dart';

class AiMaterialGeneratorScreen extends StatefulWidget {
  const AiMaterialGeneratorScreen({super.key});

  @override
  State<AiMaterialGeneratorScreen> createState() =>
      _AiMaterialGeneratorScreenState();
}

class _AiMaterialGeneratorScreenState extends State<AiMaterialGeneratorScreen> {
  bool _processing = false;
  String _loadedFileName = '';
  List<ExtractedMaterialRow> _rows = [];

  Future<void> _processFile(String path, String name) async {
    final p = context.read<AppProvider>();
    if (p.activeProject == null) return;
    setState(() {
      _processing = true;
      _loadedFileName = name;
    });
    try {
      await StorageService.instance.saveOriginalDocument(
        sourcePath: path,
        projectNumber: p.activeProject!.projectNumber,
        projectName: p.activeProject!.projectName,
      );
      final extracted =
          await OcrService.instance.extractMaterialListFromFile(path);
      setState(() {
        _rows = extracted;
      });
    } finally {
      setState(() => _processing = false);
    }
  }

  Future<void> _pickFromCamera() async {
    final img = await ImagePicker()
        .pickImage(source: ImageSource.camera, imageQuality: 100);
    if (img != null) await _processFile(img.path, img.name);
  }

  Future<void> _pickFromGallery() async {
    final img = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 100);
    if (img != null) await _processFile(img.path, img.name);
  }

  Future<void> _pickDocument() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf', 'xlsx', 'docx', 'csv'],
    );
    if (res != null && res.files.single.path != null) {
      await _processFile(res.files.single.path!, res.files.single.name);
    }
  }

  Future<void> _confirmAndCreateMaterials() async {
    final p = context.read<AppProvider>();
    if (p.activeProject == null || _rows.isEmpty) return;

    setState(() => _processing = true);
    try {
      for (final r in _rows) {
        await p.createMaterial(
          itemNumber: r.itemNumber,
          description: r.materialDescription,
          type: r.materialType,
          grade: r.materialGrade,
          spec: r.materialSpecification,
          size: r.sizeDimension,
          docQty: r.quantity,
          unit: r.unit,
          heatDoc: r.heatNumber,
          certNo: r.certificateNumber,
          drawingNo: r.drawingNumber,
          poNo: r.poNumber,
          remarks: r.remarks,
          needsOcrReview: r.lowConfidence || r.markedUnreadable,
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Created ${_rows.length} material inspection items with checklists.')),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Material List Generator (OCR)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Upload Material List, IR, MRR, Packing List, Delivery Order, or PO',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Supports JPG, JPEG, PNG, PDF, XLSX, DOCX, CSV. Always verify OCR output before confirming.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: _processing ? null : _pickFromCamera,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text('Take Photo'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _processing ? null : _pickFromGallery,
                          icon: const Icon(Icons.photo_library),
                          label: const Text('Gallery'),
                        ),
                        OutlinedButton.icon(
                          onPressed: _processing ? null : _pickDocument,
                          icon: const Icon(Icons.upload_file),
                          label: const Text('Upload File (XLSX/DOCX/PDF/IMG)'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _rows.add(ExtractedMaterialRow(
                                itemNumber: '${_rows.length + 1}',
                              ));
                            });
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Add Row'),
                        ),
                      ],
                    ),
                    if (_loadedFileName.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text('Loaded: $_loadedFileName',
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_processing)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Expanded(
                child: _rows.isEmpty
                    ? const Center(
                        child: Text(
                            'Upload a document or add rows manually to preview extracted materials.'),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SingleChildScrollView(
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Verify')),
                              DataColumn(label: Text('Item No')),
                              DataColumn(label: Text('Description')),
                              DataColumn(label: Text('Grade')),
                              DataColumn(label: Text('Spec')),
                              DataColumn(label: Text('Size')),
                              DataColumn(label: Text('Qty')),
                              DataColumn(label: Text('Unit')),
                              DataColumn(label: Text('Heat No')),
                              DataColumn(label: Text('Cert No')),
                              DataColumn(label: Text('Actions')),
                            ],
                            rows: List.generate(_rows.length, (i) {
                              final r = _rows[i];
                              return DataRow(
                                color: WidgetStatePropertyAll(
                                  (r.lowConfidence || r.markedUnreadable)
                                      ? AppTheme.statusHold.withOpacity(0.12)
                                      : null,
                                ),
                                cells: [
                                  DataCell(
                                    IconButton(
                                      tooltip: 'Toggle Needs Verification',
                                      icon: Icon(
                                        r.lowConfidence || r.markedUnreadable
                                            ? Icons.warning_amber
                                            : Icons.check_circle_outline,
                                        color: r.lowConfidence ||
                                                r.markedUnreadable
                                            ? AppTheme.statusHold
                                            : AppTheme.statusAccept,
                                      ),
                                      onPressed: () => setState(() {
                                        r.markedUnreadable = !r.markedUnreadable;
                                        r.lowConfidence = false;
                                      }),
                                    ),
                                  ),
                                  DataCell(TextFormField(
                                    initialValue: r.itemNumber,
                                    onChanged: (v) => r.itemNumber = v,
                                  )),
                                  DataCell(SizedBox(
                                    width: 180,
                                    child: TextFormField(
                                      initialValue: r.materialDescription,
                                      onChanged: (v) =>
                                          r.materialDescription = v,
                                    ),
                                  )),
                                  DataCell(TextFormField(
                                    initialValue: r.materialGrade,
                                    onChanged: (v) => r.materialGrade = v,
                                  )),
                                  DataCell(TextFormField(
                                    initialValue: r.materialSpecification,
                                    onChanged: (v) =>
                                        r.materialSpecification = v,
                                  )),
                                  DataCell(TextFormField(
                                    initialValue: r.sizeDimension,
                                    onChanged: (v) => r.sizeDimension = v,
                                  )),
                                  DataCell(SizedBox(
                                    width: 70,
                                    child: TextFormField(
                                      initialValue: '${r.quantity}',
                                      keyboardType: TextInputType.number,
                                      onChanged: (v) => r.quantity =
                                          double.tryParse(v) ?? 0,
                                    ),
                                  )),
                                  DataCell(SizedBox(
                                    width: 60,
                                    child: TextFormField(
                                      initialValue: r.unit,
                                      onChanged: (v) => r.unit = v,
                                    ),
                                  )),
                                  DataCell(TextFormField(
                                    initialValue: r.heatNumber,
                                    onChanged: (v) => r.heatNumber = v,
                                  )),
                                  DataCell(TextFormField(
                                    initialValue: r.certificateNumber,
                                    onChanged: (v) => r.certificateNumber = v,
                                  )),
                                  DataCell(Row(
                                    children: [
                                      if (i > 0)
                                        IconButton(
                                          tooltip: 'Merge with row above',
                                          icon: const Icon(Icons.merge_type,
                                              size: 18),
                                          onPressed: () {
                                            setState(() {
                                              _rows[i - 1].materialDescription =
                                                  '${_rows[i - 1].materialDescription} ${r.materialDescription}'
                                                      .trim();
                                              _rows.removeAt(i);
                                            });
                                          },
                                        ),
                                      IconButton(
                                        tooltip: 'Delete Row',
                                        icon: const Icon(Icons.delete_outline,
                                            size: 18, color: Colors.red),
                                        onPressed: () =>
                                            setState(() => _rows.removeAt(i)),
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
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton.icon(
                  onPressed: _rows.isEmpty || _processing
                      ? null
                      : _confirmAndCreateMaterials,
                  icon: const Icon(Icons.playlist_add_check),
                  label: Text(
                      'Confirm & Generate ${_rows.length} Material Checklists'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
