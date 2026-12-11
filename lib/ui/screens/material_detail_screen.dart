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

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant MaterialDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index >= widget.materials.length) {
      _index = widget.materials.isEmpty ? 0 : widget.materials.length - 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.materials.isEmpty) {
      return const Center(child: Text('No material selected.'));
    }
    final p = context.watch<AppProvider>();
    final m = widget.materials[_index];
    final photos = p.materialPhotosMap[m.id] ?? [];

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
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed:
                        _index > 0 ? () => setState(() => _index--) : null,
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
                  StatusBadge(status: m.inspectionStatus),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Duplicate Material Form',
                    icon: const Icon(Icons.copy_all),
                    onPressed: () => p.duplicateMaterial(m),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _index < widget.materials.length - 1
                        ? () => setState(() => _index++)
                        : null,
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
                  const Text('Material Information',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _field('Item Number', m.itemNumber,
                          (v) => p.saveMaterial(m.copyWith(itemNumber: v))),
                      _field(
                          'Material Description',
                          m.materialDescription,
                          (v) => p.saveMaterial(
                              m.copyWith(materialDescription: v)),
                          width: 280),
                      _field('Material Type', m.materialType,
                          (v) => p.saveMaterial(m.copyWith(materialType: v))),
                      _field('Material Grade', m.materialGrade,
                          (v) => p.saveMaterial(m.copyWith(materialGrade: v))),
                      _field(
                          'Specification',
                          m.materialSpecification,
                          (v) => p.saveMaterial(
                              m.copyWith(materialSpecification: v))),
                      _field('Size / Dimension', m.sizeDimension,
                          (v) => p.saveMaterial(m.copyWith(sizeDimension: v))),
                      _field(
                          'Nominal Thickness',
                          m.nominalThickness,
                          (v) => p.saveMaterial(
                              m.copyWith(nominalThickness: v))),
                      _field('Unit', m.unit,
                          (v) => p.saveMaterial(m.copyWith(unit: v)),
                          width: 100),
                      _field('PO Number', m.poNumber,
                          (v) => p.saveMaterial(m.copyWith(poNumber: v))),
                      _field('DO Number', m.doNumber,
                          (v) => p.saveMaterial(m.copyWith(doNumber: v))),
                      _field('Manufacturer', m.manufacturer,
                          (v) => p.saveMaterial(m.copyWith(manufacturer: v))),
                      _field(
                          'Country of Origin',
                          m.countryOfOrigin,
                          (v) =>
                              p.saveMaterial(m.copyWith(countryOfOrigin: v))),
                      _field(
                          'Inspection Location',
                          m.inspectionLocation,
                          (v) => p.saveMaterial(
                              m.copyWith(inspectionLocation: v))),
                      _field('Inspector Name', m.inspectorName,
                          (v) => p.saveMaterial(m.copyWith(inspectorName: v))),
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
                      _field(
                          'Doc Quantity',
                          '${m.documentQuantity}',
                          (v) => p.saveMaterial(m.copyWith(
                              documentQuantity: double.tryParse(v) ?? 0))),
                      _field(
                          'Actual Quantity',
                          '${m.actualQuantity}',
                          (v) => p.saveMaterial(m.copyWith(
                              actualQuantity: double.tryParse(v) ?? 0))),
                      SizedBox(
                        width: 200,
                        child: InputDecorator(
                          decoration: const InputDecoration(
                              labelText: 'Quantity Difference'),
                          child: Text(
                            '${m.quantityDifference.toStringAsFixed(2)} ${m.unit}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: m.hasQuantityMismatch
                                  ? AppTheme.statusReject
                                  : AppTheme.statusAccept,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (m.hasQuantityMismatch)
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
                      _field('Heat Number (Document)', m.heatNumberDoc,
                          (v) => p.saveMaterial(m.copyWith(heatNumberDoc: v))),
                      _field(
                          'Heat Number (Actual)',
                          m.heatNumberActual,
                          (v) =>
                              p.saveMaterial(m.copyWith(heatNumberActual: v))),
                      _field(
                          'Certificate Number',
                          m.certificateNumber,
                          (v) => p.saveMaterial(
                              m.copyWith(certificateNumber: v))),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String>(
                          value: m.heatVerificationResult,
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
                              p.saveMaterial(
                                  m.copyWith(heatVerificationResult: v));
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
                  ...List.generate(m.checklist.length, (ci) {
                    final item = m.checklist[ci];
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
                                final updated =
                                    List<PhysicalChecklistItem>.from(
                                        m.checklist);
                                updated[ci] = item.copyWith(result: v);
                                p.saveMaterial(m.copyWith(checklist: updated));
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextFormField(
                              key: ValueKey('${m.id}-chk-$ci-${item.remarks}'),
                              initialValue: item.remarks,
                              decoration:
                                  const InputDecoration(hintText: 'Remarks'),
                              onFieldSubmitted: (v) {
                                final updated =
                                    List<PhysicalChecklistItem>.from(
                                        m.checklist);
                                updated[ci] = item.copyWith(remarks: v);
                                p.saveMaterial(m.copyWith(checklist: updated));
                              },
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
            status:
                byCat(AppConstants.photoCatAdditional).isEmpty ? 'Optional' : 'Complete',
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
              child: Row(
                children: [
                  Expanded(
                    child: CheckboxListTile(
                      value: m.docsConfirmed,
                      title: const Text(
                          'Confirm 4 Mandatory Photo Categories Complete'),
                      onChanged: (v) =>
                          p.saveMaterial(m.copyWith(docsConfirmed: v ?? false)),
                    ),
                  ),
                  DropdownButton<String>(
                    value: AppConstants.materialStatuses
                            .contains(m.inspectionStatus)
                        ? m.inspectionStatus
                        : AppConstants.statusPending,
                    items: AppConstants.materialStatuses
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        p.saveMaterial(m.copyWith(inspectionStatus: v));
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, String value, ValueChanged<String> onSubmitted,
      {double width = 190}) {
    return SizedBox(
      width: width,
      child: TextFormField(
        key: ValueKey('$label-$value'),
        initialValue: value,
        decoration: InputDecoration(labelText: label),
        onFieldSubmitted: onSubmitted,
      ),
    );
  }
}
