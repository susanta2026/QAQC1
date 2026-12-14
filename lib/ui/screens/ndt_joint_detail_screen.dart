import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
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
  String? _loadedJointId;

  final _jointNoCtrl = TextEditingController();
  final _vesselNoCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _weldTypeCtrl = TextEditingController();
  final _weldSizeCtrl = TextEditingController();
  final _matSpecCtrl = TextEditingController();
  final _indTypeCtrl = TextEditingController();
  final _indLocCtrl = TextEditingController();
  final _indSizeCtrl = TextEditingController();
  final _acceptCriteriaCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  String _relevance = 'None';
  String _evaluationStatus = AppConstants.statusPending;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    if (widget.joints.isNotEmpty) {
      _loadFromJoint(widget.joints[_index]);
    }
  }

  @override
  void didUpdateWidget(covariant NdtJointDetailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.joints.isEmpty) {
      _loadedJointId = null;
      return;
    }
    if (_index >= widget.joints.length) {
      _index = widget.joints.length - 1;
    }
    final current = widget.joints[_index];
    if (current.id != _loadedJointId) {
      _loadFromJoint(current);
    }
  }

  void _loadFromJoint(NdtJoint j) {
    _loadedJointId = j.id;
    _jointNoCtrl.text = j.jointNumber;
    _vesselNoCtrl.text = j.vesselNumber;
    _locationCtrl.text = j.jointLocation;
    _weldTypeCtrl.text = j.weldType;
    _weldSizeCtrl.text = j.weldSize;
    _matSpecCtrl.text = j.materialSpecification;
    _indTypeCtrl.text = j.typeOfIndication;
    _indLocCtrl.text = j.locationOfIndication;
    _indSizeCtrl.text = j.sizeOfIndication;
    _acceptCriteriaCtrl.text = j.acceptanceCriteria;
    _remarksCtrl.text = j.remarks;

    _relevance = ['None', 'Relevant', 'Non-Relevant']
            .contains(j.indicationRelevance)
        ? j.indicationRelevance
        : 'None';
    _evaluationStatus = AppConstants.ndtStatuses.contains(j.evaluationResult)
        ? j.evaluationResult
        : AppConstants.statusPending;
  }

  @override
  void dispose() {
    _jointNoCtrl.dispose();
    _vesselNoCtrl.dispose();
    _locationCtrl.dispose();
    _weldTypeCtrl.dispose();
    _weldSizeCtrl.dispose();
    _matSpecCtrl.dispose();
    _indTypeCtrl.dispose();
    _indLocCtrl.dispose();
    _indSizeCtrl.dispose();
    _acceptCriteriaCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  NdtJoint _buildEditedJoint(NdtJoint base) {
    return base.copyWith(
      jointNumber: _jointNoCtrl.text.trim(),
      vesselNumber: _vesselNoCtrl.text.trim(),
      jointLocation: _locationCtrl.text.trim(),
      weldType: _weldTypeCtrl.text.trim(),
      weldSize: _weldSizeCtrl.text.trim(),
      materialSpecification: _matSpecCtrl.text.trim(),
      typeOfIndication: _indTypeCtrl.text.trim(),
      locationOfIndication: _indLocCtrl.text.trim(),
      sizeOfIndication: _indSizeCtrl.text.trim(),
      acceptanceCriteria: _acceptCriteriaCtrl.text.trim(),
      indicationRelevance: _relevance,
      evaluationResult: _evaluationStatus,
      inspectionStatus: _evaluationStatus,
      remarks: _remarksCtrl.text.trim(),
    );
  }

  Future<void> _saveCurrent(AppProvider p, NdtJoint base) async {
    final edited = _buildEditedJoint(base);
    await p.saveJoint(edited);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Perubahan ${edited.jointCode} berhasil disimpan.'),
        ),
      );
    }
  }

  Future<void> _saveAsNew(AppProvider p, NdtJoint base) async {
    final nameCtrl = TextEditingController(
      text: _jointNoCtrl.text.trim().isEmpty
          ? 'W-Copy'
          : '${_jointNoCtrl.text.trim()} (Copy)',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save As (Simpan sebagai Joint Baru)'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Nomor Joint Baru',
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
      final edited = _buildEditedJoint(base);
      final created = await p.duplicateJoint(
        edited,
        newJointNumber: nameCtrl.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Disimpan sebagai joint baru: ${created.jointCode}'),
          ),
        );
      }
    }
  }

  void _goToIndex(int nextIndex) {
    setState(() {
      _index = nextIndex;
      _loadFromJoint(widget.joints[_index]);
    });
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
                        child: Text(
                          '${j.jointCode} — Joint ${j.jointNumber} (Vessel: ${j.vesselNumber})',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                      StatusBadge(status: _evaluationStatus),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _index < widget.joints.length - 1
                            ? () => _goToIndex(_index + 1)
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _actionButtonsRow(p, j),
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
                  _field('Joint Number', _jointNoCtrl),
                  _field('Vessel Number', _vesselNoCtrl),
                  _field('Joint Location', _locationCtrl),
                  _field('Weld Type', _weldTypeCtrl),
                  _field('Weld Size', _weldSizeCtrl),
                  _field('Material Spec', _matSpecCtrl),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          PhotoCategoryCard(
            title: 'Before Inspection Photos',
            subtitle:
                'Weld surface condition, joint area & identification before PT',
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
                      _field('Type of Indication', _indTypeCtrl),
                      _field('Location of Indication', _indLocCtrl),
                      _field('Size of Indication', _indSizeCtrl),
                      _field('Acceptance Criteria', _acceptCriteriaCtrl),
                      SizedBox(
                        width: 200,
                        child: DropdownButtonFormField<String>(
                          value: _relevance,
                          decoration:
                              const InputDecoration(labelText: 'Relevance'),
                          items: ['None', 'Relevant', 'Non-Relevant']
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _relevance = v);
                            }
                          },
                        ),
                      ),
                      SizedBox(
                        width: 220,
                        child: DropdownButtonFormField<String>(
                          value: _evaluationStatus,
                          decoration: const InputDecoration(
                              labelText: 'Evaluation / Status'),
                          items: AppConstants.ndtStatuses
                              .map((e) =>
                                  DropdownMenuItem(value: e, child: Text(e)))
                              .toList(),
                          onChanged: (v) {
                            if (v != null) {
                              setState(() => _evaluationStatus = v);
                            }
                          },
                        ),
                      ),
                      _field('Remarks', _remarksCtrl, width: 340),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _actionButtonsRow(p, j),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButtonsRow(AppProvider p, NdtJoint j) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.navyBlue,
              side: const BorderSide(color: AppTheme.navyBlue),
              padding: const EdgeInsets.symmetric(vertical: 11),
            ),
            onPressed: () => _saveAsNew(p, j),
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
            onPressed: () => _saveCurrent(p, j),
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
  }) {
    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
