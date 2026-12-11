import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/ndt_model.dart';
import '../../providers/app_provider.dart';
import '../widgets/photo_category_card.dart';
import '../widgets/status_badge.dart';

class NdtJointDetailView extends StatefulWidget {
  final List<NdtJoint> joints;
  final int initialIndex;

  const NdtJointDetailView({
    super.key,
    required this.joints,
    this.initialIndex = 0,
  });

  @override
  State<NdtJointDetailView> createState() => _NdtJointDetailViewState();
}

class _NdtJointDetailViewState extends State<NdtJointDetailView> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.joints.isEmpty) {
      return const Center(child: Text('No joint selected.'));
    }
    final p = context.watch<AppProvider>();
    final j = widget.joints[_index];
    final photos = p.jointPhotosMap[j.id] ?? [];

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
                    child: Text(
                      '${j.jointCode} — Joint ${j.jointNumber} (Vessel: ${j.vesselNumber})',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  StatusBadge(status: j.inspectionStatus),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _index < widget.joints.length - 1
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
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  _field('Joint Number', j.jointNumber,
                      (v) => p.saveJoint(j.copyWith(jointNumber: v))),
                  _field('Vessel Number', j.vesselNumber,
                      (v) => p.saveJoint(j.copyWith(vesselNumber: v))),
                  _field('Joint Location', j.jointLocation,
                      (v) => p.saveJoint(j.copyWith(jointLocation: v))),
                  _field('Weld Type', j.weldType,
                      (v) => p.saveJoint(j.copyWith(weldType: v))),
                  _field('Weld Size', j.weldSize,
                      (v) => p.saveJoint(j.copyWith(weldSize: v))),
                  _field('Material Spec', j.materialSpecification,
                      (v) => p.saveJoint(j.copyWith(materialSpecification: v))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          PhotoCategoryCard(
            title: 'Before Inspection Photos',
            subtitle: 'Weld surface condition, joint area & identification before PT',
            status: byCat(AppConstants.ndtPhotoBefore).isEmpty
                ? 'Missing'
                : 'Complete',
            photos: byCat(AppConstants.ndtPhotoBefore),
            onAddPhoto: (path, cap) => p.addJointPhoto(
                joint: j,
                category: AppConstants.ndtPhotoBefore,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteJointPhoto(target);
            },
          ),
          PhotoCategoryCard(
            title: 'After Inspection Photos',
            subtitle: 'Developer result, indications found & evaluation',
            status: byCat(AppConstants.ndtPhotoAfter).isEmpty
                ? 'Missing'
                : 'Complete',
            photos: byCat(AppConstants.ndtPhotoAfter),
            onAddPhoto: (path, cap) => p.addJointPhoto(
                joint: j,
                category: AppConstants.ndtPhotoAfter,
                sourcePath: path,
                caption: cap),
            onDeletePhoto: (id) async {
              final target = photos.firstWhere((x) => x.id == id);
              await p.deleteJointPhoto(target);
            },
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('NDT Evaluation & Acceptance Criteria',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      _field('Type of Indication', j.typeOfIndication,
                          (v) => p.saveJoint(j.copyWith(typeOfIndication: v))),
                      _field(
                          'Location of Indication',
                          j.locationOfIndication,
                          (v) =>
                              p.saveJoint(j.copyWith(locationOfIndication: v))),
                      _field('Size of Indication', j.sizeOfIndication,
                          (v) => p.saveJoint(j.copyWith(sizeOfIndication: v))),
                      _field(
                          'Acceptance Criteria',
                          j.acceptanceCriteria,
                          (v) =>
                              p.saveJoint(j.copyWith(acceptanceCriteria: v))),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String>(
                          value: ['None', 'Relevant', 'Non-Relevant']
                                  .contains(j.indicationRelevance)
                              ? j.indicationRelevance
                              : 'None',
                          decoration: const InputDecoration(
                              labelText: 'Relevance'),
                          items: ['None', 'Relevant', 'Non-Relevant']
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              p.saveJoint(j.copyWith(indicationRelevance: v));
                            }
                          },
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: DropdownButtonFormField<String>(
                          value: AppConstants.ndtStatuses
                                  .contains(j.evaluationResult)
                              ? j.evaluationResult
                              : AppConstants.statusPending,
                          decoration: const InputDecoration(
                              labelText: 'Evaluation / Status'),
                          items: AppConstants.ndtStatuses
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              p.saveJoint(j.copyWith(
                                  evaluationResult: v, inspectionStatus: v));
                            }
                          },
                        ),
                      ),
                      _field('Remarks', j.remarks,
                          (v) => p.saveJoint(j.copyWith(remarks: v)),
                          width: 340),
                    ],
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
