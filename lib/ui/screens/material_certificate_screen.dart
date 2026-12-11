import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/id_generator.dart';
import '../../data/models/certificate_model.dart';
import '../../data/models/material_model.dart';
import '../../providers/app_provider.dart';
import '../../services/ocr_service.dart';
import '../../services/storage_service.dart';
import '../widgets/status_badge.dart';

class MaterialCertificateScreen extends StatefulWidget {
  const MaterialCertificateScreen({super.key});

  @override
  State<MaterialCertificateScreen> createState() =>
      _MaterialCertificateScreenState();
}

class _MaterialCertificateScreenState extends State<MaterialCertificateScreen> {
  MaterialCertificate? _selectedCert;
  MaterialItem? _selectedMaterial;

  Future<void> _addCertificateDialog(BuildContext context) async {
    final p = context.read<AppProvider>();
    if (p.activeProject == null) return;

    final certNoCtrl = TextEditingController();
    final mfgCtrl = TextEditingController();
    final heatCtrl = TextEditingController();
    final gradeCtrl = TextEditingController();
    final specCtrl = TextEditingController();
    final utsCtrl = TextEditingController();
    final ysCtrl = TextEditingController();
    final elCtrl = TextEditingController();
    final hardCtrl = TextEditingController();
    String filePath = '';
    String fileName = '';

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: const Text('Upload & Register Material Test Certificate (MTC)'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: Text(fileName.isEmpty
                        ? 'Upload Certificate (PDF/JPG/PNG)'
                        : fileName),
                    onPressed: () async {
                      final res = await FilePicker.platform.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
                      );
                      if (res != null && res.files.single.path != null) {
                        final savedPath =
                            await StorageService.instance.saveOriginalDocument(
                          sourcePath: res.files.single.path!,
                          projectNumber: p.activeProject!.projectNumber,
                          projectName: p.activeProject!.projectName,
                        );
                        setDlgState(() {
                          filePath = savedPath;
                          fileName = res.files.single.name;
                        });
                        if (!savedPath.toLowerCase().endsWith('.pdf')) {
                          final ocr = await OcrService.instance
                              .extractMtcFromImage(savedPath);
                          if (ocr.certificateNumber.isNotEmpty) {
                            certNoCtrl.text = ocr.certificateNumber;
                          }
                          if (ocr.heatNumber.isNotEmpty) {
                            heatCtrl.text = ocr.heatNumber;
                          }
                          if (ocr.materialGrade.isNotEmpty) {
                            gradeCtrl.text = ocr.materialGrade;
                          }
                          if (ocr.materialSpecification.isNotEmpty) {
                            specCtrl.text = ocr.materialSpecification;
                          }
                          if (ocr.tensileStrength.isNotEmpty) {
                            utsCtrl.text = ocr.tensileStrength;
                          }
                          if (ocr.yieldStrength.isNotEmpty) {
                            ysCtrl.text = ocr.yieldStrength;
                          }
                          if (ocr.elongation.isNotEmpty) {
                            elCtrl.text = ocr.elongation;
                          }
                          if (ocr.hardness.isNotEmpty) {
                            hardCtrl.text = ocr.hardness;
                          }
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                      controller: certNoCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Certificate Number *')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: heatCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Heat Number *')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: mfgCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Manufacturer')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: gradeCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Material Grade')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: specCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Specification')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: utsCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Tensile Strength')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: ysCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Yield Strength')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: elCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Elongation')),
                  const SizedBox(height: 8),
                  TextField(
                      controller: hardCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Hardness')),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                if (certNoCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Save Certificate'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && context.mounted) {
      final now = IdGenerator.nowIso();
      final cert = MaterialCertificate(
        id: IdGenerator.newUuid(),
        projectId: p.activeProject!.id,
        certificateNumber: certNoCtrl.text.trim(),
        manufacturer: mfgCtrl.text.trim(),
        heatNumber: heatCtrl.text.trim(),
        materialGrade: gradeCtrl.text.trim(),
        materialSpecification: specCtrl.text.trim(),
        tensileStrength: utsCtrl.text.trim(),
        yieldStrength: ysCtrl.text.trim(),
        elongation: elCtrl.text.trim(),
        hardness: hardCtrl.text.trim(),
        filePath: filePath,
        fileName: fileName,
        createdAt: now,
        updatedAt: now,
      );
      await p.saveCertificate(cert);
      setState(() => _selectedCert = cert);
    }
  }

  String _compare(String a, String b) {
    if (a.trim().isEmpty || b.trim().isEmpty) {
      return AppConstants.verifyNotVerified;
    }
    return a.trim().toLowerCase() == b.trim().toLowerCase()
        ? AppConstants.verifyMatch
        : AppConstants.verifyNotMatch;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AppProvider>();
    if (p.activeProject == null) {
      return const Center(child: Text('Select a project first.'));
    }

    final cert = _selectedCert ??
        (p.projectCertificates.isNotEmpty ? p.projectCertificates.first : null);
    final mat = _selectedMaterial ??
        (p.projectMaterials.isNotEmpty ? p.projectMaterials.first : null);

    final comparisonRows = (cert != null && mat != null)
        ? [
            CertificateVerificationRow(
              parameter: 'Certificate Number',
              materialListValue: mat.certificateNumber,
              actualMaterialValue: mat.certificateNumber,
              certificateValue: cert.certificateNumber,
              result: _compare(mat.certificateNumber, cert.certificateNumber),
            ),
            CertificateVerificationRow(
              parameter: 'Heat Number',
              materialListValue: mat.heatNumberDoc,
              actualMaterialValue: mat.heatNumberActual,
              certificateValue: cert.heatNumber,
              result: _compare(mat.heatNumberActual, cert.heatNumber),
            ),
            CertificateVerificationRow(
              parameter: 'Material Grade',
              materialListValue: mat.materialGrade,
              actualMaterialValue: mat.materialGrade,
              certificateValue: cert.materialGrade,
              result: _compare(mat.materialGrade, cert.materialGrade),
            ),
            CertificateVerificationRow(
              parameter: 'Specification',
              materialListValue: mat.materialSpecification,
              actualMaterialValue: mat.materialSpecification,
              certificateValue: cert.materialSpecification,
              result: _compare(
                  mat.materialSpecification, cert.materialSpecification),
            ),
            CertificateVerificationRow(
              parameter: 'Manufacturer',
              materialListValue: mat.manufacturer,
              actualMaterialValue: mat.manufacturer,
              certificateValue: cert.manufacturer,
              result: _compare(mat.manufacturer, cert.manufacturer),
            ),
          ]
        : <CertificateVerificationRow>[];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Material Certificate (MTC) Verification',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navyBlue)),
              ),
              ElevatedButton.icon(
                onPressed: () => _addCertificateDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('Upload MTC'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 280,
                  child: Card(
                    child: p.projectCertificates.isEmpty
                        ? const Center(
                            child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No MTC uploaded yet.'),
                          ))
                        : ListView.builder(
                            itemCount: p.projectCertificates.length,
                            itemBuilder: (ctx, i) {
                              final c = p.projectCertificates[i];
                              return ListTile(
                                selected: cert?.id == c.id,
                                title: Text(c.certificateNumber,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(
                                    'Heat: ${c.heatNumber}\nGrade: ${c.materialGrade}'),
                                isThreeLine: true,
                                onTap: () => setState(() => _selectedCert = c),
                              );
                            },
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: cert == null
                          ? const Center(
                              child: Text('Select or upload an MTC to verify.'))
                          : SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                            'MTC: ${cert.certificateNumber} (Heat: ${cert.heatNumber})',
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold)),
                                      ),
                                      if (p.projectMaterials.isNotEmpty)
                                        DropdownButton<String>(
                                          value: mat?.id,
                                          items: p.projectMaterials
                                              .map((m) => DropdownMenuItem(
                                                  value: m.id,
                                                  child: Text(
                                                      '${m.materialCode} (${m.heatNumberActual})')))
                                              .toList(),
                                          onChanged: (id) {
                                            setState(() {
                                              _selectedMaterial = p
                                                  .projectMaterials
                                                  .firstWhere(
                                                      (x) => x.id == id);
                                            });
                                          },
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                      'Mechanical: UTS ${cert.tensileStrength} | YS ${cert.yieldStrength} | EL ${cert.elongation} | Hardness ${cert.hardness}'),
                                  const SizedBox(height: 14),
                                  if (comparisonRows.isNotEmpty)
                                    DataTable(
                                      columns: const [
                                        DataColumn(label: Text('Parameter')),
                                        DataColumn(
                                            label: Text('Material List')),
                                        DataColumn(
                                            label: Text('Actual Material')),
                                        DataColumn(label: Text('Certificate')),
                                        DataColumn(label: Text('Result')),
                                      ],
                                      rows: comparisonRows
                                          .map((r) => DataRow(cells: [
                                                DataCell(Text(r.parameter)),
                                                DataCell(
                                                    Text(r.materialListValue)),
                                                DataCell(Text(
                                                    r.actualMaterialValue)),
                                                DataCell(
                                                    Text(r.certificateValue)),
                                                DataCell(StatusBadge(
                                                    status: r.result)),
                                              ]))
                                          .toList(),
                                    ),
                                  const SizedBox(height: 12),
                                  if (mat != null)
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await p.linkCertificateToMaterials(
                                            cert, [mat.id]);
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(SnackBar(
                                                  content: Text(
                                                      'Linked ${cert.certificateNumber} to ${mat.materialCode} without duplicating files.')));
                                        }
                                      },
                                      icon: const Icon(Icons.link),
                                      label: Text(
                                          'Link MTC to ${mat.materialCode}'),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
