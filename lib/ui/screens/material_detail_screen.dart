import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/material_model.dart';
import '../../providers/app_provider.dart';
import '../widgets/photo_category_card.dart';
import '../widgets/status_badge.dart';

class MaterialDetailView extends StatefulWidget {
  final List<MaterialItem> materials;
  final int initialIndex;

  const MaterialDetailView({
    super.key,
    required this.materials,
    this.initialIndex = 0,
  });

  @override
  State<MaterialDetailView> createState() => _MaterialDetailViewState();
}

class _MaterialDetailViewState extends State<MaterialDetailView> {
  late int _index;
  String? _loadedMaterialId;

  final _itemNoCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _gradeCtrl = TextEditingController();
  final _specCtrl = TextEditingController();
  final _sizeCtrl = TextEditingController();
  final _thickCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _poCtrl = TextEditingController();
  final _doCtrl = TextEditingController();
  final _mfgCtrl = TextEditingController();
  final _originCtrl = TextEditingController();
  final _locCtrl = TextEditingController();
  final _inspectorCtrl = TextEditingController();
  final _docQtyCtrl = TextEditingController();
  final _actualQtyCtrl = TextEditingController();
  final _heatDocCtrl = TextEditingController();
  final _heatActualCtrl = TextEditingController();
  final _certNoCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  String _heatVerify = AppConstants.verifyNotVerified;
  String _status = AppConstants.statusPending;
  bool _docsConfirmed = false;
  List<PhysicalChecklistItem> _checklist = [];
  List<TextEditingController> _checklistRemarkCtrls = [];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    if (widget.materials.isNotEmpty) {
      _loadFromMaterial(widget.materials[_index]);
    }
  }

  @override
  void didUpdateWidget(covariant MaterialDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.materials.isEmpty) {
      _loadedMaterialId = null;
      return;
    }
    if (_index >= widget.materials.length) {
      _index = widget.materials.length - 1;
    }
    final current = widget.materials[_index];
    if (current.id != _loadedMaterialId) {
      _loadFromMaterial(current);
    }
  }

  void _disposeChecklistCtrls() {
    for (final c in _checklistRemarkCtrls) {
      c.dispose();
    }
    _checklistRemarkCtrls = [];
  }

  void _loadFromMaterial(MaterialItem m) {
    _loadedMaterialId = m.id;
    _itemNoCtrl.text = m.itemNumber;
    _descCtrl.text = m.materialDescription;
    _typeCtrl.text = m.materialType;
    _gradeCtrl.text = m.materialGrade;
    _specCtrl.text = m.materialSpecification;
    _sizeCtrl.text = m.sizeDimension;
    _thickCtrl.text = m.nominalThickness;
    _unitCtrl.text = m.unit;
    _poCtrl.text = m.poNumber;
    _doCtrl.text = m.doNumber;
    _mfgCtrl.text = m.manufacturer;
    _originCtrl.text = m.countryOfOrigin;
    _locCtrl.text = m.inspectionLocation;
    _inspectorCtrl.text = m.inspectorName;
    _docQtyCtrl.text = '${m.documentQuantity}';
    _actualQtyCtrl.text = '${m.actualQuantity}';
    _heatDocCtrl.text = m.heatNumberDoc;
    _heatActualCtrl.text = m.heatNumberActual;
    _certNoCtrl.text = m.certificateNumber;
    _remarksCtrl.text = m.remarks;

    _heatVerify = [
      AppConstants.verifyMatch,
      AppConstants.verifyNotMatch,
      AppConstants.verifyNotVerified,
    ].contains(m.heatVerificationResult)
        ? m.heatVerificationResult
        : AppConstants.verifyNotVerified;

    _status = AppConstants.materialStatuses.contains(m.inspectionStatus)
        ? m.inspectionStatus
        : AppConstants.statusPending;
    _docsConfirmed = m.docsConfirmed;

    _disposeChecklistCtrls();
    _checklist = List<PhysicalChecklistItem>.from(m.checklist);
    _checklistRemarkCtrls = _checklist
        .map((item) => TextEditingController(text: item.remarks))
        .toList();
  }

  @override
  void dispose() {
    _itemNoCtrl.dispose();
    _descCtrl.dispose();
    _typeCtrl.dispose();
    _gradeCtrl.dispose();
    _specCtrl.dispose();
    _sizeCtrl.dispose();
    _thickCtrl.dispose();
    _unitCtrl.dispose();
    _poCtrl.dispose();
    _doCtrl.dispose();
    _mfgCtrl.dispose();
    _originCtrl.dispose();
    _locCtrl.dispose();
    _inspectorCtrl.dispose();
    _docQtyCtrl.dispose();
    _actualQtyCtrl.dispose();
    _heatDocCtrl.dispose();
    _heatActualCtrl.dispose();
    _certNoCtrl.dispose();
    _remarksCtrl.dispose();
    _disposeChecklistCtrls();
    super.dispose();
  }

  MaterialItem _buildEditedMaterial(MaterialItem base) {
    final updatedChecklist = List<PhysicalChecklistItem>.generate(
      _checklist.length,
      (i) => _checklist[i].copyWith(
        remarks: _checklistRemarkCtrls[i].text.trim(),
      ),
    );
    return base.copyWith(
      itemNumber: _itemNoCtrl.text.trim(),
      materialDescription: _descCtrl.text.trim(),
      materialType: _typeCtrl.text.trim(),
      materialGrade: _gradeCtrl.text.trim(),
      materialSpecification: _specCtrl.text.trim(),
      sizeDimension: _sizeCtrl.text.trim(),
      nominalThickness: _thickCtrl.text.trim(),
      unit: _unitCtrl.text.trim(),
      poNumber: _poCtrl.text.trim(),
      doNumber: _doCtrl.text.trim(),
      manufacturer: _mfgCtrl.text.trim(),
      countryOfOrigin: _originCtrl.text.trim(),
      inspectionLocation: _locCtrl.text.trim(),
      inspectorName: _inspectorCtrl.text.trim(),
      documentQuantity: double.tryParse(_docQtyCtrl.text.trim()) ?? 0,
      actualQuantity: double.tryParse(_actualQtyCtrl.text.trim()) ?? 0,
      heatNumberDoc: _heatDocCtrl.text.trim(),
      heatNumberActual: _heatActualCtrl.text.trim(),
      certificateNumber: _certNoCtrl.text.trim(),
      heatVerificationResult: _heatVerify,
      inspectionStatus: _status,
      docsConfirmed: _docsConfirmed,
      remarks: _remarksCtrl.text.trim(),
      checklist: updatedChecklist,
    );
  }

  Future<void> _saveCurrent(AppProvider p, MaterialItem base) async {
    final edited = _buildEditedMaterial(base);
    await p.saveMaterial(edited);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Perubahan ${edited.materialCode} berhasil disimpan.'),
        ),
      );
    }
  }

  Future<void> _saveAsNew(AppProvider p, MaterialItem base) async {
    final nameCtrl = TextEditingController(
      text: _descCtrl.text.trim().isEmpty
          ? 'New Material Copy'
          : '${_descCtrl.text.trim()} (Copy)',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save As (Simpan sebagai Item Baru)'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Deskripsi Material Baru',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save As'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final edited = _buildEditedMaterial(base).copyWith(
        materialDescription: nameCtrl.text.trim(),
      );
      final created = await p.duplicateMaterial(edited);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Disimpan sebagai item baru: ${created.materialCode}'),
          ),
        );
      }
    }
  }

  void _goToIndex(int nextIndex) {
    setState(() {
      _index = nextIndex;
      _loadFromMaterial(widget.materials[_index]);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.materials.isEmpty) {
      return const Center(child: Text('No material selected.'));
    }
    final p = context.watch<AppProvider>();
    final m = widget.materials[_index];
    final photos = p.materialPhotosMap[m.id] ?? [];

    final docQtyVal = double.tryParse(_docQtyCtrl.text.trim()) ?? 0;
    final actualQtyVal = double.tryParse(_actualQtyCtrl.text.trim()) ?? 0;
    final qtyDiff = actualQtyVal - docQtyVal;
    final hasMismatch = qtyDiff.abs() > 0.0001;

    List<PhotoItemDisplay> byCat(String cat) => photos
        .where((ph) => ph.category == cat)
        .map((ph) => PhotoItemDisplay(
              id: ph.id,
              filePath: ph.filePath,
              fileName: ph.fileName,
              caption: ph.caption,
              timestamp: ph.timestamp,
            ))
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed:
                            _index > 0 ? () => _goToIndex(_index - 1) : null,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${m.materialCode} — ${m.materialDescription}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                            Text(
                              'Item ${_index + 1} of ${widget.materials.length} | Heat: ${m.heatNumberActual}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(status: _status),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _index < widget.materials.length - 1
                            ? () => _goToIndex(_index + 1)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _actionButtonsRow(p, m),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Material Information',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _field('Item Number', _itemNoCtrl),
                      _field('Material Description', _descCtrl, width: 280),
                      _field('Material Type', _typeCtrl),
                      _field('Material Grade', _gradeCtrl),
                      _field('Specification', _specCtrl),
                      _field('Size / Dimension', _sizeCtrl),
                      _field('Nominal Thickness', _thickCtrl),
                      _field('Unit', _unitCtrl, width: 100),
                      _field('PO Number', _poCtrl),
                      _field('DO Number', _doCtrl),
                      _field('Manufacturer', _mfgCtrl),
                      _field('Country of Origin', _originCtrl),
                      _field('Inspection Location', _locCtrl),
                      _field('Inspector Name', _inspectorCtrl),
                      _field('Remarks', _remarksCtrl, width: 280),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quantity & Heat Number Verification',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _field('Doc Quantity', _docQtyCtrl,
                          numeric: true, onChanged: (_) => setState(() {})),
                      _field('Actual Quantity', _actualQtyCtrl,
                          numeric: true, onChanged: (_) => setState(() {})),
                      SizedBox(
                        width: 200,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                              labelText: 'Quantity Difference'),
                          child: Text(
                            '${qtyDiff.toStringAsFixed(2)} ${_unitCtrl.text}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: hasMismatch
                                  ? AppTheme.statusReject
                                  : AppTheme.statusAccept,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (hasMismatch)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(8),
                      color: AppTheme.statusHold.withOpacity(0.15),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber,
                              color: AppTheme.statusHold),
                          SizedBox(width: 8),
                          Expanded(
                              child: Text(
                                  'Warning: Actual Quantity differs from Document Quantity.')),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _field('Heat Number (Document)', _heatDocCtrl),
                      _field('Heat Number (Actual)', _heatActualCtrl),
                      _field('Certificate Number', _certNoCtrl),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String>(
                          value: _heatVerify,
                          decoration: const InputDecoration(
                              labelText: 'Heat Verification'),
                          items: const [
                            AppConstants.verifyMatch,
                            AppConstants.verifyNotMatch,
                            AppConstants.verifyNotVerified,
                          ]
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _heatVerify = v);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Physical Condition Inspection Checklist',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 8),
                  ...List.generate(_checklist.length, (ci) {
                    final item = _checklist[ci];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(flex: 2, child: Text(item.name)),
                          Expanded(
                            flex: 2,
                            child: DropdownButtonFormField<String>(
                              value: AppConstants.checklistOptions
                                      .contains(item.result)
                                  ? item.result
                                  : 'Accept',
                              items: AppConstants.checklistOptions
                                  .map((o) => DropdownMenuItem(
                                      value: o, child: Text(o)))
                                  .toList(),
                              onChanged: (v) {
                                if (v == null) return;
                                setState(() {
                                  _checklist[ci] = item.copyWith(result: v);
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _checklistRemarkCtrls[ci],
                              decoration:
                                  const InputDecoration(hintText: 'Remarks'),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text('Mandatory Photo Documentation (4 Categories)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          PhotoCategoryCard(
            title: '1. Quantity Documentation',
            subtitle: 'Overall material, count, or grouped bundle photos',
            status: p.categoryPhotoStatus(m.id, AppConstants.photoCatQuantity),
            photos: byCat(AppConstants.photoCatQuantity),
            onAddPhoto: (path, cap) => p.addMaterialPhoto(
                material: m,
                category: AppConstants.photoCatQuantity,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteMaterialPhoto(target);
            },
          ),
          PhotoCategoryCard(
            title: '2. Physical Condition Documentation',
            subtitle: 'Surface, rust, scratch, dent, deformation, or damage',
            status: p.categoryPhotoStatus(m.id, AppConstants.photoCatPhysical),
            photos: byCat(AppConstants.photoCatPhysical),
            onAddPhoto: (path, cap) => p.addMaterialPhoto(
                material: m,
                category: AppConstants.photoCatPhysical,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteMaterialPhoto(target);
            },
          ),
          PhotoCategoryCard(
            title: '3. Heat Number Documentation',
            subtitle: 'Clear stencil/stamped Heat Number & material marking',
            status:
                p.categoryPhotoStatus(m.id, AppConstants.photoCatHeatNumber),
            photos: byCat(AppConstants.photoCatHeatNumber),
            onAddPhoto: (path, cap) => p.addMaterialPhoto(
                material: m,
                category: AppConstants.photoCatHeatNumber,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteMaterialPhoto(target);
            },
          ),
          PhotoCategoryCard(
            title: '4. Material Certificate Documentation',
            subtitle: 'MTC photo, scan, or PDF document',
            status:
                p.categoryPhotoStatus(m.id, AppConstants.photoCatCertificate),
            photos: byCat(AppConstants.photoCatCertificate),
            onAddPhoto: (path, cap) => p.addMaterialPhoto(
                material: m,
                category: AppConstants.photoCatCertificate,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteMaterialPhoto(target);
            },
          ),
          PhotoCategoryCard(
            title: '5. Additional Documentation',
            subtitle: 'Optional supporting photos',
            status: byCat(AppConstants.photoCatAdditional).isEmpty
                ? 'Optional'
                : 'Complete',
            photos: byCat(AppConstants.photoCatAdditional),
            onAddPhoto: (path, cap) => p.addMaterialPhoto(
                material: m,
                category: AppConstants.photoCatAdditional,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteMaterialPhoto(target);
            },
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CheckboxListTile(
                          value: _docsConfirmed,
                          title: const Text(
                              'Confirm 4 Mandatory Photo Categories Complete'),
                          onChanged: (v) =>
                              setState(() => _docsConfirmed = v ?? false),
                        ),
                      ),
                      DropdownButton<String>(
                        value: _status,
                        items: AppConstants.materialStatuses
                            .map((s) =>
                                DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _status = v);
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _actionButtonsRow(p, m),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButtonsRow(AppProvider p, MaterialItem m) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.navyBlue,
              side: const BorderSide(color: AppTheme.navyBlue),
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
            onPressed: () => _saveAsNew(p, m),
            icon: const Icon(Icons.save_as, size: 18),
            label: const Text('Save As'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
            onPressed: () => _saveCurrent(p, m),
            icon: const Icon(Icons.save, size: 18),
            label: const Text('Save'),
          ),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    double width = 190,
    bool numeric = false,
    ValueChanged<String>? onChanged,
  }) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }
}
