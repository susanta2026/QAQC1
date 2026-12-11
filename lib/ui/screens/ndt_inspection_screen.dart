import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ndt_model.dart';
import '../../providers/app_provider.dart';
import '../widgets/status_badge.dart';
import 'ndt_joint_detail_screen.dart';

class NdtInspectionScreen extends StatefulWidget {
  const NdtInspectionScreen({super.key});

  @override
  State<NdtInspectionScreen> createState() => _NdtInspectionScreenState();
}

class _NdtInspectionScreenState extends State<NdtInspectionScreen> {
  NdtInspection? _selectedNdt;
  bool _isSpreadsheetMode = true;
  int _selectedJointIdx = 0;
  String _search = '';

  Future<void> _createNdtDialog(BuildContext context) async {
    final eqCtrl = TextEditingController();
    final vesCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New NDT Penetrant Test (PT) Inspection'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: eqCtrl,
                decoration:
                    const InputDecoration(labelText: 'Equipment Name *')),
            const SizedBox(height: 10),
            TextField(
                controller: vesCtrl,
                decoration:
                    const InputDecoration(labelText: 'Vessel Number *')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (eqCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final created = await context.read<AppProvider>().createNdtInspection(
            equipmentName: eqCtrl.text.trim(),
            vesselNumber: vesCtrl.text.trim(),
          );
      setState(() => _selectedNdt = created);
    }
  }

  Future<void> _editNdtParamsDialog(
      BuildContext context, NdtInspection ndt) async {
    final p = context.read<AppProvider>();
    final eqNo = TextEditingController(text: ndt.equipmentNumber);
    final loc = TextEditingController(text: ndt.inspectionLocation);
    final matSpec = TextEditingController(text: ndt.materialSpecification);
    final weldProc = TextEditingController(text: ndt.weldingProcess);
    final std = TextEditingController(text: ndt.inspectionStandard);
    final proc = TextEditingController(text: ndt.inspectionProcedure);
    final pen = TextEditingController(text: ndt.penetrantType);
    final penBatch = TextEditingController(text: ndt.penetrantBatchNumber);
    final dev = TextEditingController(text: ndt.developerType);
    final devBatch = TextEditingController(text: ndt.developerBatchNumber);
    final cln = TextEditingController(text: ndt.cleanerType);
    final clnBatch = TextEditingController(text: ndt.cleanerBatchNumber);
    final ambT = TextEditingController(text: ndt.ambientTemperature);
    final surfT = TextEditingController(text: ndt.surfaceTemperature);
    final dwell = TextEditingController(text: ndt.dwellTime);
    final devTime = TextEditingController(text: ndt.developmentTime);

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('NDT PT Parameters & Consumables'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _dlgField('Equipment Number', eqNo),
                _dlgField('Location', loc),
                _dlgField('Material Spec', matSpec),
                _dlgField('Welding Process', weldProc),
                _dlgField('Inspection Standard', std),
                _dlgField('Inspection Procedure', proc),
                _dlgField('Penetrant Type', pen),
                _dlgField('Penetrant Batch', penBatch),
                _dlgField('Developer Type', dev),
                _dlgField('Developer Batch', devBatch),
                _dlgField('Cleaner Type', cln),
                _dlgField('Cleaner Batch', clnBatch),
                _dlgField('Ambient Temp', ambT),
                _dlgField('Surface Temp', surfT),
                _dlgField('Dwell Time', dwell),
                _dlgField('Development Time', devTime),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      final updated = ndt.copyWith(
        equipmentNumber: eqNo.text.trim(),
        inspectionLocation: loc.text.trim(),
        materialSpecification: matSpec.text.trim(),
        weldingProcess: weldProc.text.trim(),
        inspectionStandard: std.text.trim(),
        inspectionProcedure: proc.text.trim(),
        penetrantType: pen.text.trim(),
        penetrantBatchNumber: penBatch.text.trim(),
        developerType: dev.text.trim(),
        developerBatchNumber: devBatch.text.trim(),
        cleanerType: cln.text.trim(),
        cleanerBatchNumber: clnBatch.text.trim(),
        ambientTemperature: ambT.text.trim(),
        surfaceTemperature: surfT.text.trim(),
        dwellTime: dwell.text.trim(),
        developmentTime: devTime.text.trim(),
      );
      await p.saveNdtInspection(updated);
      setState(() => _selectedNdt = updated);
    }
  }

  Widget _dlgField(String label, TextEditingController ctrl) => SizedBox(
        width: 240,
        child: TextField(
          controller: ctrl,
          decoration: InputDecoration(labelText: label),
        ),
      );

  Widget _jointPhotoCell(NdtJoint j, String category, AppProvider p) {
    final photos = (p.jointPhotosMap[j.id] ?? [])
        .where((ph) => ph.category == category)
        .toList();
    return PopupMenuButton<String>(
      onSelected: (action) async {
        if (action == 'camera') {
          final img = await ImagePicker()
              .pickImage(source: ImageSource.camera, imageQuality: 100);
          if (img != null) {
            await p.addJointPhoto(
                joint: j, category: category, sourcePath: img.path);
          }
        } else if (action == 'gallery') {
          final img = await ImagePicker()
              .pickImage(source: ImageSource.gallery, imageQuality: 100);
          if (img != null) {
            await p.addJointPhoto(
                joint: j, category: category, sourcePath: img.path);
          }
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'camera', child: Text('Take Photo (Camera)')),
        PopupMenuItem(value: 'gallery', child: Text('Upload from Gallery')),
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
            if (photos.isNotEmpty && File(photos.first.filePath).existsSync())
              Image.file(File(photos.first.filePath),
                  width: 26, height: 26, fit: BoxFit.cover)
            else
              Icon(Icons.camera_alt,
                  size: 16,
                  color: photos.isEmpty
                      ? AppTheme.statusHold
                      : AppTheme.statusAccept),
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
      return const Center(child: Text('Please select a Project first.'));
    }

    final ndt = _selectedNdt ??
        (p.projectNdtInspections.isNotEmpty
            ? p.projectNdtInspections.first
            : null);
    final joints = (ndt != null ? (p.ndtJointsMap[ndt.id] ?? []) : <NdtJoint>[])
        .where((j) {
      if (_search.isEmpty) return true;
      final q = _search.toLowerCase();
      return j.jointNumber.toLowerCase().contains(q) ||
          j.jointCode.toLowerCase().contains(q) ||
          j.vesselNumber.toLowerCase().contains(q);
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
              const Text('NDT Penetrant Test (PT) Inspection',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navyBlue)),
              Wrap(
                spacing: 8,
                children: [
                  if (p.projectNdtInspections.isNotEmpty)
                    DropdownButton<String>(
                      value: ndt?.id,
                      items: p.projectNdtInspections
                          .map((x) => DropdownMenuItem(
                              value: x.id,
                              child: Text('${x.vesselNumber} - ${x.equipmentName}')))
                          .toList(),
                      onChanged: (id) {
                        setState(() {
                          _selectedNdt = p.projectNdtInspections
                              .firstWhere((x) => x.id == id);
                        });
                      },
                    ),
                  ElevatedButton.icon(
                    onPressed: () => _createNdtDialog(context),
                    icon: const Icon(Icons.add),
                    label: const Text('New PT Inspection'),
                  ),
                ],
              ),
            ],
          ),
          if (ndt != null) ...[
            const SizedBox(height: 10),
            Card(
              child: ListTile(
                title: Text(
                    '${ndt.equipmentName} (Vessel: ${ndt.vesselNumber}) • Std: ${ndt.inspectionStandard}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(
                    'Penetrant: ${ndt.penetrantType} (${ndt.penetrantBatchNumber}) | Dwell: ${ndt.dwellTime} | Dev: ${ndt.developmentTime}'),
                trailing: OutlinedButton.icon(
                  icon: const Icon(Icons.tune),
                  label: const Text('PT Parameters'),
                  onPressed: () => _editNdtParamsDialog(context, ndt),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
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
                        label: Text('Detail Joint View')),
                  ],
                  selected: {_isSpreadsheetMode},
                  onSelectionChanged: (s) =>
                      setState(() => _isSpreadsheetMode = s.first),
                ),
                SizedBox(
                  width: 220,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search Joint No / Vessel...',
                      prefixIcon: Icon(Icons.search, size: 18),
                    ),
                    onChanged: (v) => setState(() => _search = v.trim()),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => p.createJoint(ndt),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Joint'),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Expanded(
            child: ndt == null
                ? const Center(
                    child: Text(
                        'Create a New PT Inspection to start adding weld joints.'))
                : joints.isEmpty
                    ? const Center(
                        child: Text('No joints yet. Click "Add Joint" above.'))
                    : _isSpreadsheetMode
                        ? Card(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: SingleChildScrollView(
                                child: DataTable(
                                  columnSpacing: 14,
                                  columns: const [
                                    DataColumn(label: Text('No.')),
                                    DataColumn(label: Text('Vessel No')),
                                    DataColumn(label: Text('Joint No')),
                                    DataColumn(label: Text('Location')),
                                    DataColumn(label: Text('Weld Type')),
                                    DataColumn(label: Text('Material Spec')),
                                    DataColumn(label: Text('Date')),
                                    DataColumn(label: Text('Before Photo')),
                                    DataColumn(label: Text('After Photo')),
                                    DataColumn(label: Text('Indication')),
                                    DataColumn(label: Text('Evaluation')),
                                    DataColumn(label: Text('Status')),
                                    DataColumn(label: Text('Remarks')),
                                  ],
                                  rows: List.generate(joints.length, (i) {
                                    final j = joints[i];
                                    return DataRow(cells: [
                                      DataCell(Text('${j.itemNo}')),
                                      DataCell(Text(j.vesselNumber)),
                                      DataCell(InkWell(
                                        onTap: () => setState(() {
                                          _selectedJointIdx = i;
                                          _isSpreadsheetMode = false;
                                        }),
                                        child: Text(j.jointNumber,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.navyBlue,
                                                decoration:
                                                    TextDecoration.underline)),
                                      )),
                                      DataCell(Text(j.jointLocation)),
                                      DataCell(Text(j.weldType)),
                                      DataCell(Text(j.materialSpecification)),
                                      DataCell(Text(j.inspectionDate)),
                                      DataCell(_jointPhotoCell(
                                          j, AppConstants.ndtPhotoBefore, p)),
                                      DataCell(_jointPhotoCell(
                                          j, AppConstants.ndtPhotoAfter, p)),
                                      DataCell(Text(j.typeOfIndication)),
                                      DataCell(Text(j.evaluationResult)),
                                      DataCell(
                                          StatusBadge(status: j.inspectionStatus)),
                                      DataCell(Text(j.remarks)),
                                    ]);
                                  }),
                                ),
                              ),
                            ),
                          )
                        : NdtJointDetailView(
                            joints: joints,
                            initialIndex: _selectedJointIdx >= joints.length
                                ? 0
                                : _selectedJointIdx,
                          ),
          ),
        ],
      ),
    );
  }
}
