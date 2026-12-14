import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/ndt_model.dart';
import '../../providers/app_provider.dart';
import '../widgets/quick_export_button.dart';
import '../widgets/status_badge.dart';
import 'ndt_joint_detail_screen.dart';
import 'project_management_screen.dart';

class NdtInspectionScreen extends StatefulWidget {
  const NdtInspectionScreen({super.key});

  @override
  State<NdtInspectionScreen> createState() => _NdtInspectionScreenState();
}

class _NdtInspectionScreenState extends State<NdtInspectionScreen> {
  NdtInspection? _selectedNdt;
  String _viewMode = 'card'; // 'card', 'table', 'detail'
  bool _initializedMode = false;
  int _selectedJointIdx = 0;
  String _search = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initializedMode) {
      _initializedMode = true;
      final width = MediaQuery.of(context).size.width;
      _viewMode = width >= 900 ? 'table' : 'card';
    }
  }

  Future<void> _createNdtDialog(BuildContext context) async {
    final eqCtrl = TextEditingController();
    final vesCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Buat Inspeksi NDT PT Baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: eqCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nama Equipment *')),
            const SizedBox(height: 10),
            TextField(
                controller: vesCtrl,
                decoration:
                    const InputDecoration(labelText: 'Nomor Vessel *')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              if (eqCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Buat'),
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
        title: const Text('Parameter & Consumable PT'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _dlgField('Equipment Number', eqNo),
                _dlgField('Lokasi', loc),
                _dlgField('Material Spec', matSpec),
                _dlgField('Welding Process', weldProc),
                _dlgField('Standar Inspeksi', std),
                _dlgField('Prosedur Inspeksi', proc),
                _dlgField('Tipe Penetrant', pen),
                _dlgField('Batch Penetrant', penBatch),
                _dlgField('Tipe Developer', dev),
                _dlgField('Batch Developer', devBatch),
                _dlgField('Tipe Cleaner', cln),
                _dlgField('Batch Cleaner', clnBatch),
                _dlgField('Suhu Ruangan', ambT),
                _dlgField('Suhu Permukaan', surfT),
                _dlgField('Dwell Time', dwell),
                _dlgField('Development Time', devTime),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Simpan')),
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

  Widget _jointPhotoChip(NdtJoint j, String category, AppProvider p) {
    final photos = (p.jointPhotosMap[j.id] ?? [])
        .where((ph) => ph.category == category)
        .toList();
    final hasPhoto = photos.isNotEmpty;

    return PopupMenuButton<String>(
      onSelected: (action) async {
        if (action == 'camera') {
          final img = await ImagePicker()
              .pickImage(source: ImageSource.camera, imageQuality: 100);
          if (img != null) {
            await p.addJointPhoto(
                joint: j, category: category, sourcePath: img.path);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content:
                        Text('Foto disimpan & ditambahkan ke Galeri (Q-Inspect)')),
              );
            }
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
        PopupMenuItem(value: 'camera', child: Text('Ambil Foto (Kamera)')),
        PopupMenuItem(value: 'gallery', child: Text('Pilih dari Galeri')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
              hasPhoto ? Icons.check_circle : Icons.camera_alt_outlined,
              size: 15,
              color: hasPhoto ? AppTheme.statusAccept : AppTheme.textMuted,
            ),
            const SizedBox(width: 5),
            Text(
              '$category (${photos.length})',
              style: TextStyle(
                fontSize: 12,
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Clean Header
          Row(
            children: [
              const Expanded(
                child: Text(
                  'NDT Penetrant Test (PT)',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.navyBlue,
                  ),
                ),
              ),
              const QuickExportButton(reportType: 'NDT'),
              const SizedBox(width: 6),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onPressed: () => _createNdtDialog(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('PT Baru'),
              ),
            ],
          ),
          if (p.projectNdtInspections.isNotEmpty && ndt != null) ...[
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: ndt.id,
                          items: p.projectNdtInspections
                              .map((x) => DropdownMenuItem(
                                    value: x.id,
                                    child: Text(
                                      '${x.vesselNumber} - ${x.equipmentName}',
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14),
                                    ),
                                  ))
                              .toList(),
                          onChanged: (id) {
                            setState(() {
                              _selectedNdt = p.projectNdtInspections
                                  .firstWhere((x) => x.id == id);
                            });
                          },
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Parameter PT',
                      icon: const Icon(Icons.tune, color: AppTheme.navyBlue),
                      onPressed: () => _editNdtParamsDialog(context, ndt),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Cari Joint No / Vessel...',
                      prefixIcon: Icon(Icons.search, size: 18),
                    ),
                    onChanged: (v) => setState(() => _search = v.trim()),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => p.createJoint(ndt),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Joint'),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
            const SizedBox(height: 10),
          ],
          Expanded(
            child: ndt == null
                ? const Center(
                    child: Text(
                      'Belum ada inspeksi NDT PT.\nTekan "+ PT Baru" untuk memulai.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted),
                    ),
                  )
                : joints.isEmpty
                    ? const Center(
                        child: Text(
                          'Belum ada joint.\nTekan "+ Joint" untuk menambahkan.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.textMuted),
                        ),
                      )
                    : _viewMode == 'card'
                        ? _buildJointCardList(joints, p)
                        : _viewMode == 'table'
                            ? _buildJointTable(joints, p)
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

  Widget _buildJointCardList(List<NdtJoint> joints, AppProvider p) {
    return ListView.separated(
      itemCount: joints.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) {
        final j = joints[i];
        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() {
              _selectedJointIdx = i;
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
                        '${j.jointCode} • Joint ${j.jointNumber}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppTheme.navyBlue,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(status: j.inspectionStatus),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Lokasi: ${j.jointLocation.isEmpty ? '-' : j.jointLocation} • Weld: ${j.weldType.isEmpty ? '-' : j.weldType}',
                    style: const TextStyle(
                        fontSize: 12.5, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Indikasi: ${j.typeOfIndication} • Evaluasi: ${j.evaluationResult}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _jointPhotoChip(j, AppConstants.ndtPhotoBefore, p),
                      const SizedBox(width: 8),
                      _jointPhotoChip(j, AppConstants.ndtPhotoAfter, p),
                      const Spacer(),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.navyBlue,
                          side: const BorderSide(color: AppTheme.navyBlue),
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                        onPressed: () => setState(() {
                          _selectedJointIdx = i;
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

  Widget _buildJointTable(List<NdtJoint> joints, AppProvider p) {
    return Card(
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
                    _viewMode = 'detail';
                  }),
                  child: Text(j.jointNumber,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.navyBlue,
                          decoration: TextDecoration.underline)),
                )),
                DataCell(Text(j.jointLocation)),
                DataCell(Text(j.weldType)),
                DataCell(Text(j.materialSpecification)),
                DataCell(Text(j.inspectionDate)),
                DataCell(_jointPhotoChip(j, AppConstants.ndtPhotoBefore, p)),
                DataCell(_jointPhotoChip(j, AppConstants.ndtPhotoAfter, p)),
                DataCell(Text(j.typeOfIndication)),
                DataCell(Text(j.evaluationResult)),
                DataCell(StatusBadge(status: j.inspectionStatus)),
                DataCell(Text(j.remarks)),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}
