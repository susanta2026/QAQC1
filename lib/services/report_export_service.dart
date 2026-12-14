import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../data/models/certificate_model.dart';
import '../data/models/material_model.dart';
import '../data/models/ndt_model.dart';
import '../data/models/project_model.dart';
import '../data/models/report_config_model.dart';
import 'storage_service.dart';

class _NormalizedImage {
  final Uint8List bytes;
  final int width;
  final int height;
  const _NormalizedImage(this.bytes, this.width, this.height);
}

class ReportExportService {
  static final ReportExportService instance = ReportExportService._();
  ReportExportService._();

  String _safeFile(String s) =>
      s.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_');

  Future<_NormalizedImage?> _loadNormalizedJpeg(
    String filePath, {
    int maxWidth = 1000,
  }) async {
    try {
      final f = File(filePath);
      if (!await f.exists()) return null;
      final lower = filePath.toLowerCase();
      if (lower.endsWith('.pdf')) return null;

      final raw = await f.readAsBytes();
      final decoded = img.decodeImage(raw);
      if (decoded == null) return null;

      var processed = img.bakeOrientation(decoded);
      if (processed.width > maxWidth) {
        processed = img.copyResize(processed, width: maxWidth);
      }
      final jpgBytes = Uint8List.fromList(img.encodeJpg(processed, quality: 85));
      return _NormalizedImage(jpgBytes, processed.width, processed.height);
    } catch (_) {
      return null;
    }
  }

  // ===========================================================================
  // 1. PDF EXPORT
  // ===========================================================================
  Future<String> exportPdfReport({
    required ProjectModel project,
    required ReportConfig config,
    required List<MaterialItem> materials,
    required Map<String, List<MaterialPhoto>> materialPhotos,
    required List<MaterialCertificate> certificates,
    required List<NdtInspection> ndtInspections,
    required Map<String, List<NdtJoint>> ndtJoints,
    required Map<String, List<JointPhoto>> jointPhotos,
  }) async {
    final doc = pw.Document(title: config.reportNumber);
    final baseFormat =
        config.paperSize == 'Letter' ? PdfPageFormat.letter : PdfPageFormat.a4;
    final pageFormat =
        config.isLandscape ? baseFormat.landscape : baseFormat.portrait;

    pw.MemoryImage? companyLogo;
    if (config.companyLogoPath.isNotEmpty) {
      final norm =
          await _loadNormalizedJpeg(config.companyLogoPath, maxWidth: 400);
      if (norm != null) companyLogo = pw.MemoryImage(norm.bytes);
    }

    pw.MemoryImage? clientLogo;
    if (config.clientLogoPath.isNotEmpty) {
      final norm =
          await _loadNormalizedJpeg(config.clientLogoPath, maxWidth: 400);
      if (norm != null) clientLogo = pw.MemoryImage(norm.bytes);
    }

    pw.MemoryImage? signatureImg;
    if (config.inspectorSignatureBase64.isNotEmpty) {
      try {
        signatureImg =
            pw.MemoryImage(base64Decode(config.inspectorSignatureBase64));
      } catch (_) {}
    }

    // Pre-normalize all photos asynchronously before building PDF pages
    final matPhotoCache = <String, _NormalizedImage>{};
    for (final list in materialPhotos.values) {
      for (final ph in list) {
        final norm = await _loadNormalizedJpeg(ph.filePath, maxWidth: 900);
        if (norm != null) matPhotoCache[ph.id] = norm;
      }
    }
    final jointPhotoCache = <String, _NormalizedImage>{};
    for (final list in jointPhotos.values) {
      for (final ph in list) {
        final norm = await _loadNormalizedJpeg(ph.filePath, maxWidth: 900);
        if (norm != null) jointPhotoCache[ph.id] = norm;
      }
    }

    pw.Widget buildHeader(pw.Context ctx) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 6),
        margin: const pw.EdgeInsets.only(bottom: 10),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            bottom: pw.BorderSide(color: PdfColors.blueGrey800, width: 1),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            if (companyLogo != null)
              pw.Image(companyLogo, height: 26)
            else
              pw.Text(
                config.companyName,
                style:
                    pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
              ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  config.headerText,
                  style:
                      pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                ),
                pw.Text(
                  'Report: ${config.reportNumber} | Doc: ${config.documentNumber} | ${config.revisionNumber}',
                  style: const pw.TextStyle(fontSize: 7.5),
                ),
              ],
            ),
            if (clientLogo != null)
              pw.Image(clientLogo, height: 26)
            else
              pw.Text(
                project.projectNumber,
                style:
                    pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
              ),
          ],
        ),
      );
    }

    pw.Widget buildFooter(pw.Context ctx) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(top: 6),
        margin: const pw.EdgeInsets.only(top: 10),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: PdfColors.grey400, width: 0.5),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              config.footerText,
              style:
                  const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),
            if (config.includePageNumbers)
              pw.Text(
                'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                style:
                    const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
              ),
          ],
        ),
      );
    }

    // Cover Page
    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                if (companyLogo != null) pw.Image(companyLogo, height: 48),
                if (clientLogo != null) pw.Image(clientLogo, height: 48),
              ],
            ),
            pw.SizedBox(height: 36),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(20),
              color: PdfColor.fromHex('#0F2942'),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    config.reportType == 'NDT'
                        ? 'NDT LIQUID PENETRANT TEST (PT) REPORT'
                        : 'MATERIAL RECEIVING & QC INSPECTION REPORT',
                    style: pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  pw.Text(
                    config.companyName,
                    style: const pw.TextStyle(
                        color: PdfColors.grey300, fontSize: 11),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            _pdfInfoTable([
              ['Project Name', project.projectName],
              ['Project Number', project.projectNumber],
              ['Client / Owner', project.clientOwner],
              ['Contractor', project.contractor],
              ['Vendor / Manufacturer', project.vendorManufacturer],
              ['Project Location', project.projectLocation],
              ['Report Number', config.reportNumber],
              [
                'Document / Revision',
                '${config.documentNumber} / ${config.revisionNumber}'
              ],
              [
                'Generated Date',
                DateTime.now().toIso8601String().substring(0, 10)
              ],
            ]),
            pw.Spacer(),
            pw.Text(
              'Prepared via Q-Inspect QA/QC Management System',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          ],
        ),
      ),
    );

    if (config.reportType == 'MATERIAL') {
      final acceptCount =
          materials.where((m) => m.inspectionStatus == 'Accept').length;
      final rejectCount =
          materials.where((m) => m.inspectionStatus == 'Reject').length;
      final holdCount =
          materials.where((m) => m.inspectionStatus == 'Hold').length;
      final pendingCount =
          materials.length - acceptCount - rejectCount - holdCount;

      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(28),
          header: buildHeader,
          footer: buildFooter,
          build: (ctx) => [
            _pdfSectionTitle('1. Material Inspection Summary'),
            _pdfInfoTable([
              ['Total Materials', '${materials.length}'],
              ['Accepted', '$acceptCount'],
              ['Hold', '$holdCount'],
              ['Rejected', '$rejectCount'],
              ['Pending / In Progress', '$pendingCount'],
            ]),
            pw.SizedBox(height: 14),
            _pdfSectionTitle(
                '2. Material Identification, Quantity & Heat Verification'),
            pw.TableHelper.fromTextArray(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
              cellPadding:
                  const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              headerStyle: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration:
                  pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
              cellStyle: const pw.TextStyle(fontSize: 7.2),
              columnWidths: {
                0: const pw.FlexColumnWidth(1.1),
                1: const pw.FlexColumnWidth(2.4),
                2: const pw.FlexColumnWidth(1.5),
                3: const pw.FlexColumnWidth(1.0),
                4: const pw.FlexColumnWidth(1.3),
                5: const pw.FlexColumnWidth(1.4),
                6: const pw.FlexColumnWidth(1.1),
                7: const pw.FlexColumnWidth(1.0),
              },
              headers: [
                'ID',
                'Description',
                'Grade / Spec',
                'Size',
                'Qty (Doc/Act)',
                'Heat No (Act)',
                'Cert No',
                'Status',
              ],
              data: materials
                  .map((m) => [
                        m.materialCode,
                        m.materialDescription,
                        '${m.materialGrade} ${m.materialSpecification}'.trim(),
                        m.sizeDimension,
                        '${m.documentQuantity}/${m.actualQuantity} ${m.unit}',
                        m.heatNumberActual.isEmpty
                            ? m.heatNumberDoc
                            : m.heatNumberActual,
                        m.certificateNumber,
                        m.inspectionStatus,
                      ])
                  .toList(),
            ),
            if (certificates.isNotEmpty) ...[
              pw.SizedBox(height: 14),
              _pdfSectionTitle('3. Material Certificate Summary'),
              pw.TableHelper.fromTextArray(
                border:
                    pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                cellPadding:
                    const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                headerStyle: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
                cellStyle: const pw.TextStyle(fontSize: 7.2),
                headers: [
                  'Cert No',
                  'Heat No',
                  'Grade / Spec',
                  'Manufacturer',
                  'UTS',
                  'YS',
                  'EL%',
                ],
                data: certificates
                    .map((c) => [
                          c.certificateNumber,
                          c.heatNumber,
                          '${c.materialGrade} ${c.materialSpecification}'
                              .trim(),
                          c.manufacturer,
                          c.tensileStrength,
                          c.yieldStrength,
                          c.elongation,
                        ])
                    .toList(),
              ),
            ],
            pw.SizedBox(height: 16),
            _pdfSectionTitle(
                '4. Physical Condition & Photo Documentation by Material ID'),
            ..._buildMaterialPhotoPdfBlocks(
                materials, materialPhotos, matPhotoCache, config),
            pw.SizedBox(height: 20),
            _buildSignatureBlock(signatureImg, config),
          ],
        ),
      );
    } else {
      // NDT PENETRANT TEST REPORT
      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(28),
          header: buildHeader,
          footer: buildFooter,
          build: (ctx) {
            final widgets = <pw.Widget>[];
            for (final ndt in ndtInspections) {
              final joints = ndtJoints[ndt.id] ?? [];
              widgets.add(_pdfSectionTitle(
                  'Equipment: ${ndt.equipmentName} (Vessel: ${ndt.vesselNumber})'));
              widgets.add(_pdfInfoTable([
                [
                  'Equipment No / Vessel No',
                  '${ndt.equipmentNumber} / ${ndt.vesselNumber}'
                ],
                [
                  'Inspection Date / Location',
                  '${ndt.inspectionDate} / ${ndt.inspectionLocation}'
                ],
                ['Applicable Standard', ndt.inspectionStandard],
                ['Inspection Procedure', ndt.inspectionProcedure],
                [
                  'Material Spec / Welding',
                  '${ndt.materialSpecification} / ${ndt.weldingProcess}'
                ],
                [
                  'Penetrant / Batch',
                  '${ndt.penetrantType} (${ndt.penetrantBatchNumber})'
                ],
                [
                  'Developer / Batch',
                  '${ndt.developerType} (${ndt.developerBatchNumber})'
                ],
                [
                  'Cleaner / Batch',
                  '${ndt.cleanerType} (${ndt.cleanerBatchNumber})'
                ],
                [
                  'Temp (Ambient / Surface)',
                  '${ndt.ambientTemperature} / ${ndt.surfaceTemperature}'
                ],
                [
                  'Dwell / Dev Time',
                  '${ndt.dwellTime} / ${ndt.developmentTime}'
                ],
                [
                  'Inspector / Qualification',
                  '${ndt.inspectorName} (${ndt.inspectorQualification})'
                ],
              ]));
              widgets.add(pw.SizedBox(height: 10));
              widgets.add(pw.TableHelper.fromTextArray(
                border:
                    pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                cellPadding:
                    const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                headerStyle: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration:
                    pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
                cellStyle: const pw.TextStyle(fontSize: 7.2),
                columnWidths: {
                  0: const pw.FlexColumnWidth(0.5),
                  1: const pw.FlexColumnWidth(1.0),
                  2: const pw.FlexColumnWidth(1.0),
                  3: const pw.FlexColumnWidth(1.3),
                  4: const pw.FlexColumnWidth(1.1),
                  5: const pw.FlexColumnWidth(1.2),
                  6: const pw.FlexColumnWidth(1.0),
                  7: const pw.FlexColumnWidth(0.9),
                  8: const pw.FlexColumnWidth(1.3),
                },
                headers: [
                  'No',
                  'Joint ID',
                  'Joint No',
                  'Location',
                  'Weld Type',
                  'Indication',
                  'Evaluation',
                  'Status',
                  'Remarks',
                ],
                data: joints
                    .map((j) => [
                          '${j.itemNo}',
                          j.jointCode,
                          j.jointNumber,
                          j.jointLocation,
                          '${j.weldType} ${j.weldSize}'.trim(),
                          j.typeOfIndication,
                          j.evaluationResult,
                          j.inspectionStatus,
                          j.remarks,
                        ])
                    .toList(),
              ));
              widgets.add(pw.SizedBox(height: 14));
              widgets.add(_pdfSectionTitle('Before & After Inspection Photos'));

              for (final j in joints) {
                final photos = jointPhotos[j.id] ?? [];
                final before =
                    photos.where((x) => x.category == 'Before').toList();
                final after =
                    photos.where((x) => x.category == 'After').toList();
                widgets.add(pw.Container(
                  width: double.infinity,
                  margin: const pw.EdgeInsets.only(top: 6, bottom: 4),
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 8, vertical: 5),
                  color: PdfColor.fromHex('#EBF0F5'),
                  child: pw.Text(
                    '${j.jointCode} - Joint ${j.jointNumber} (${j.jointLocation}) | Status: ${j.inspectionStatus}',
                    style: pw.TextStyle(
                        fontSize: 8.5, fontWeight: pw.FontWeight.bold),
                  ),
                ));
                widgets.add(pw.Table(
                  border:
                      pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
                  columnWidths: {
                    0: const pw.FlexColumnWidth(1),
                    1: const pw.FlexColumnWidth(1),
                  },
                  children: [
                    pw.TableRow(
                      decoration:
                          pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text('BEFORE INSPECTION',
                              style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.white)),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text('AFTER INSPECTION',
                              style: pw.TextStyle(
                                  fontSize: 8,
                                  fontWeight: pw.FontWeight.bold,
                                  color: PdfColors.white)),
                        ),
                      ],
                    ),
                    pw.TableRow(
                      children: [
                        _pdfJointPhotoCell(before, jointPhotoCache, config),
                        _pdfJointPhotoCell(after, jointPhotoCache, config),
                      ],
                    ),
                  ],
                ));
                widgets.add(pw.SizedBox(height: 8));
              }
            }
            widgets.add(pw.SizedBox(height: 16));
            widgets.add(_buildSignatureBlock(signatureImg, config));
            return widgets;
          },
        ),
      );
    }

    final outDir = await StorageService.instance.getReportOutputDir(
      projectNumber: project.projectNumber,
      projectName: project.projectName,
      format: 'PDF',
    );
    final filePath =
        p.join(outDir.path, '${_safeFile(config.reportNumber)}.pdf');
    await File(filePath).writeAsBytes(await doc.save());
    return filePath;
  }

  List<pw.Widget> _buildMaterialPhotoPdfBlocks(
    List<MaterialItem> materials,
    Map<String, List<MaterialPhoto>> materialPhotos,
    Map<String, _NormalizedImage> photoCache,
    ReportConfig config,
  ) {
    final blocks = <pw.Widget>[];
    final imgHeight = config.photoSize == 'Large'
        ? 160.0
        : (config.photoSize == 'Small' ? 95.0 : 125.0);

    for (final m in materials) {
      final photos = materialPhotos[m.id] ?? [];
      blocks.add(pw.Container(
        width: double.infinity,
        margin: const pw.EdgeInsets.only(top: 10, bottom: 4),
        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        color: PdfColor.fromHex('#EBF0F5'),
        child: pw.Text(
          '${m.materialCode} | ${m.materialDescription} | Heat: ${m.heatNumberActual.isEmpty ? '-' : m.heatNumberActual} | Status: ${m.inspectionStatus}',
          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
        ),
      ));
      if (photos.isEmpty) {
        blocks.add(pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 6),
          child: pw.Text(
            'No photos attached.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ));
        continue;
      }

      // Build clean 2-column table rows (no pw.Wrap inside MultiPage)
      final rows = <pw.TableRow>[];
      for (int i = 0; i < photos.length; i += 2) {
        final left = photos[i];
        final right = (i + 1 < photos.length) ? photos[i + 1] : null;
        rows.add(
          pw.TableRow(
            children: [
              _pdfMaterialPhotoCell(left, photoCache[left.id], imgHeight, config),
              if (right != null)
                _pdfMaterialPhotoCell(
                    right, photoCache[right.id], imgHeight, config)
              else
                pw.SizedBox(),
            ],
          ),
        );
      }

      blocks.add(
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
          columnWidths: {
            0: const pw.FlexColumnWidth(1),
            1: const pw.FlexColumnWidth(1),
          },
          children: rows,
        ),
      );
    }
    return blocks;
  }

  pw.Widget _pdfMaterialPhotoCell(
    MaterialPhoto ph,
    _NormalizedImage? norm,
    double imgHeight,
    ReportConfig config,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            ph.category.toUpperCase(),
            style: pw.TextStyle(
              fontSize: 7.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#0F2942'),
            ),
          ),
          pw.SizedBox(height: 4),
          if (norm != null)
            pw.Center(
              child: pw.Image(
                pw.MemoryImage(norm.bytes),
                height: imgHeight,
                fit: pw.BoxFit.contain,
              ),
            )
          else
            pw.Container(
              height: 40,
              alignment: pw.Alignment.center,
              color: PdfColors.grey100,
              child: pw.Text(
                '[File: ${ph.fileName}]',
                style:
                    const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
              ),
            ),
          if (config.showPhotoCaptions) ...[
            pw.SizedBox(height: 4),
            pw.Text(
              ph.caption.isEmpty ? ph.fileName : ph.caption,
              style: const pw.TextStyle(fontSize: 7),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _pdfJointPhotoCell(
    List<JointPhoto> photos,
    Map<String, _NormalizedImage> photoCache,
    ReportConfig config,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: photos.isEmpty
          ? pw.Text(
              'No photo recorded',
              style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600),
            )
          : pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: photos.map((ph) {
                final norm = photoCache[ph.id];
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    if (norm != null)
                      pw.Center(
                        child: pw.Image(
                          pw.MemoryImage(norm.bytes),
                          height: 115,
                          fit: pw.BoxFit.contain,
                        ),
                      )
                    else
                      pw.Text('[Missing: ${ph.fileName}]',
                          style: const pw.TextStyle(fontSize: 7)),
                    if (config.showPhotoCaptions) ...[
                      pw.SizedBox(height: 3),
                      pw.Text(
                        ph.caption.isEmpty ? ph.timestamp : ph.caption,
                        style: const pw.TextStyle(fontSize: 7),
                      ),
                    ],
                    pw.SizedBox(height: 6),
                  ],
                );
              }).toList(),
            ),
    );
  }

  pw.Widget _pdfSectionTitle(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(
          text,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
            color: PdfColor.fromHex('#0F2942'),
          ),
        ),
      );

  pw.Widget _pdfInfoTable(List<List<String>> rows) {
    return pw.TableHelper.fromTextArray(
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
      columnWidths: {
        0: const pw.FlexColumnWidth(2),
        1: const pw.FlexColumnWidth(4),
      },
      data: rows,
    );
  }

  pw.Widget _buildSignatureBlock(
      pw.MemoryImage? signatureImg, ReportConfig config) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
      children: [
        pw.TableRow(
          children: [
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Inspected By (QA/QC Inspector):',
                      style: pw.TextStyle(
                          fontSize: 8, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 6),
                  if (signatureImg != null)
                    pw.Image(signatureImg, height: 40)
                  else
                    pw.SizedBox(height: 40),
                  pw.Text(
                    'Date: ${DateTime.now().toIso8601String().substring(0, 10)}',
                    style: const pw.TextStyle(fontSize: 7.5),
                  ),
                ],
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(8),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Reviewed / Approved By:',
                      style: pw.TextStyle(
                          fontSize: 8, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 46),
                  pw.Text(
                    config.approvalName.isEmpty
                        ? config.approvalTitle
                        : '${config.approvalName} (${config.approvalTitle})',
                    style: const pw.TextStyle(fontSize: 7.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. EXCEL (.XLSX) EXPORT (Styled Headers, Column Widths, Status Colors)
  // ===========================================================================
  Future<String> exportExcelReport({
    required ProjectModel project,
    required ReportConfig config,
    required List<MaterialItem> materials,
    required Map<String, List<MaterialPhoto>> materialPhotos,
    required List<MaterialCertificate> certificates,
    required List<NdtJoint> joints,
    required Map<String, List<JointPhoto>> jointPhotos,
  }) async {
    final excel = Excel.createExcel();
    final summary = excel['Summary'];
    excel.delete('Sheet1');

    final headerStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0F2942'),
      fontColorHex: ExcelColor.white,
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
      verticalAlign: VerticalAlign.Center,
    );
    final titleStyle = CellStyle(
      backgroundColorHex: ExcelColor.fromHexString('#0F2942'),
      fontColorHex: ExcelColor.white,
      bold: true,
      fontSize: 13,
    );

    void styleHeaderRow(Sheet sheet, int colCount) {
      for (int c = 0; c < colCount; c++) {
        final cell = sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
        cell.cellStyle = headerStyle;
      }
    }

    void styleStatusCell(Sheet sheet, int col, int row, String status) {
      final cell = sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
      if (status == 'Accept') {
        cell.cellStyle = CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('#DCFCE7'),
          fontColorHex: ExcelColor.fromHexString('#166534'),
          bold: true,
        );
      } else if (status == 'Reject' || status == 'Repair Required') {
        cell.cellStyle = CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('#FEE2E2'),
          fontColorHex: ExcelColor.fromHexString('#991B1B'),
          bold: true,
        );
      } else if (status == 'Hold' || status == 'Re-inspection Required') {
        cell.cellStyle = CellStyle(
          backgroundColorHex: ExcelColor.fromHexString('#FEF3C7'),
          fontColorHex: ExcelColor.fromHexString('#92400E'),
          bold: true,
        );
      }
    }

    // Summary Sheet
    summary.appendRow([TextCellValue('Q-INSPECT QA/QC REPORT SUMMARY')]);
    summary
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
        .cellStyle = titleStyle;
    summary.appendRow([
      TextCellValue('Project'),
      TextCellValue('${project.projectNumber} - ${project.projectName}')
    ]);
    summary.appendRow(
        [TextCellValue('Client / Owner'), TextCellValue(project.clientOwner)]);
    summary.appendRow(
        [TextCellValue('Report Number'), TextCellValue(config.reportNumber)]);
    summary.appendRow(
        [TextCellValue('Total Materials'), IntCellValue(materials.length)]);
    summary
        .appendRow([TextCellValue('Total NDT Joints'), IntCellValue(joints.length)]);
    summary.setColumnWidth(0, 24);
    summary.setColumnWidth(1, 45);

    // Material Inspection Sheet
    final matSheet = excel['Material Inspection'];
    final matHeaders = [
      'Material ID',
      'Item No',
      'Description',
      'Type',
      'Grade',
      'Specification',
      'Size',
      'Doc Qty',
      'Actual Qty',
      'Diff',
      'Unit',
      'Heat (Doc)',
      'Heat (Actual)',
      'Heat Verify',
      'Cert No',
      'Status',
      'Remarks',
    ];
    matSheet.appendRow(matHeaders.map((h) => TextCellValue(h)).toList());
    styleHeaderRow(matSheet, matHeaders.length);

    final matWidths = [
      14.0, 10.0, 32.0, 14.0, 14.0, 18.0, 16.0, 10.0, 11.0, 10.0, 10.0, 16.0,
      16.0, 14.0, 18.0, 14.0, 28.0
    ];
    for (int i = 0; i < matWidths.length; i++) {
      matSheet.setColumnWidth(i, matWidths[i]);
    }
    for (int r = 0; r < materials.length; r++) {
      final m = materials[r];
      matSheet.appendRow([
        TextCellValue(m.materialCode),
        TextCellValue(m.itemNumber),
        TextCellValue(m.materialDescription),
        TextCellValue(m.materialType),
        TextCellValue(m.materialGrade),
        TextCellValue(m.materialSpecification),
        TextCellValue(m.sizeDimension),
        DoubleCellValue(m.documentQuantity),
        DoubleCellValue(m.actualQuantity),
        DoubleCellValue(m.quantityDifference),
        TextCellValue(m.unit),
        TextCellValue(m.heatNumberDoc),
        TextCellValue(m.heatNumberActual),
        TextCellValue(m.heatVerificationResult),
        TextCellValue(m.certificateNumber),
        TextCellValue(m.inspectionStatus),
        TextCellValue(m.remarks),
      ]);
      styleStatusCell(matSheet, 15, r + 1, m.inspectionStatus);
    }

    // Physical Checklist Sheet
    final chkSheet = excel['Material Checklist'];
    chkSheet.appendRow([
      TextCellValue('Material ID'),
      TextCellValue('Checklist Item'),
      TextCellValue('Result'),
      TextCellValue('Remarks'),
    ]);
    styleHeaderRow(chkSheet, 4);
    chkSheet.setColumnWidth(0, 16);
    chkSheet.setColumnWidth(1, 36);
    chkSheet.setColumnWidth(2, 14);
    chkSheet.setColumnWidth(3, 28);
    for (final m in materials) {
      for (final c in m.checklist) {
        chkSheet.appendRow([
          TextCellValue(m.materialCode),
          TextCellValue(c.name),
          TextCellValue(c.result),
          TextCellValue(c.remarks),
        ]);
      }
    }

    // Certificate Sheet
    final certSheet = excel['Certificate Verification'];
    certSheet.appendRow([
      TextCellValue('Certificate No'),
      TextCellValue('Heat No'),
      TextCellValue('Grade'),
      TextCellValue('Specification'),
      TextCellValue('Manufacturer'),
      TextCellValue('Tensile Strength'),
      TextCellValue('Yield Strength'),
      TextCellValue('Elongation'),
      TextCellValue('Hardness'),
    ]);
    styleHeaderRow(certSheet, 9);
    for (int i = 0; i < 9; i++) {
      certSheet.setColumnWidth(i, 20);
    }
    for (final c in certificates) {
      certSheet.appendRow([
        TextCellValue(c.certificateNumber),
        TextCellValue(c.heatNumber),
        TextCellValue(c.materialGrade),
        TextCellValue(c.materialSpecification),
        TextCellValue(c.manufacturer),
        TextCellValue(c.tensileStrength),
        TextCellValue(c.yieldStrength),
        TextCellValue(c.elongation),
        TextCellValue(c.hardness),
      ]);
    }

    // NDT Joints Sheet
    final ndtSheet = excel['NDT Joint List'];
    final ndtHeaders = [
      'No',
      'Joint ID',
      'Vessel No',
      'Joint No',
      'Location',
      'Weld Type',
      'Material Spec',
      'Indication Type',
      'Relevance',
      'Evaluation',
      'Status',
      'Remarks',
    ];
    ndtSheet.appendRow(ndtHeaders.map((h) => TextCellValue(h)).toList());
    styleHeaderRow(ndtSheet, ndtHeaders.length);
    final ndtWidths = [
      8.0, 14.0, 16.0, 14.0, 22.0, 16.0, 18.0, 18.0, 16.0, 16.0, 14.0, 28.0
    ];
    for (int i = 0; i < ndtWidths.length; i++) {
      ndtSheet.setColumnWidth(i, ndtWidths[i]);
    }
    for (int r = 0; r < joints.length; r++) {
      final j = joints[r];
      ndtSheet.appendRow([
        IntCellValue(j.itemNo),
        TextCellValue(j.jointCode),
        TextCellValue(j.vesselNumber),
        TextCellValue(j.jointNumber),
        TextCellValue(j.jointLocation),
        TextCellValue(j.weldType),
        TextCellValue(j.materialSpecification),
        TextCellValue(j.typeOfIndication),
        TextCellValue(j.indicationRelevance),
        TextCellValue(j.evaluationResult),
        TextCellValue(j.inspectionStatus),
        TextCellValue(j.remarks),
      ]);
      styleStatusCell(ndtSheet, 10, r + 1, j.inspectionStatus);
    }

    // Photo Index Sheet
    final photoSheet = excel['Photo Documentation Index'];
    photoSheet.appendRow([
      TextCellValue('Module'),
      TextCellValue('Entity ID'),
      TextCellValue('Category'),
      TextCellValue('File Name'),
      TextCellValue('Caption'),
      TextCellValue('Timestamp'),
      TextCellValue('File Path'),
    ]);
    styleHeaderRow(photoSheet, 7);
    photoSheet.setColumnWidth(0, 14);
    photoSheet.setColumnWidth(1, 20);
    photoSheet.setColumnWidth(2, 16);
    photoSheet.setColumnWidth(3, 28);
    photoSheet.setColumnWidth(4, 28);
    photoSheet.setColumnWidth(5, 22);
    photoSheet.setColumnWidth(6, 48);

    for (final entry in materialPhotos.entries) {
      for (final ph in entry.value) {
        photoSheet.appendRow([
          TextCellValue('Material'),
          TextCellValue(entry.key),
          TextCellValue(ph.category),
          TextCellValue(ph.fileName),
          TextCellValue(ph.caption),
          TextCellValue(ph.timestamp),
          TextCellValue(ph.filePath),
        ]);
      }
    }
    for (final entry in jointPhotos.entries) {
      for (final ph in entry.value) {
        photoSheet.appendRow([
          TextCellValue('NDT'),
          TextCellValue(entry.key),
          TextCellValue(ph.category),
          TextCellValue(ph.fileName),
          TextCellValue(ph.caption),
          TextCellValue(ph.timestamp),
          TextCellValue(ph.filePath),
        ]);
      }
    }

    final outDir = await StorageService.instance.getReportOutputDir(
      projectNumber: project.projectNumber,
      projectName: project.projectName,
      format: 'Excel',
    );
    final filePath =
        p.join(outDir.path, '${_safeFile(config.reportNumber)}.xlsx');
    final bytes = excel.encode();
    if (bytes != null) {
      await File(filePath).writeAsBytes(bytes);
    }
    return filePath;
  }

  // ===========================================================================
  // 3. WORD (.DOCX) EDITABLE EXPORT (Valid OOXML Drawing + Styled Grid Tables)
  // ===========================================================================
  Future<String> exportWordDocxReport({
    required ProjectModel project,
    required ReportConfig config,
    required List<MaterialItem> materials,
    required Map<String, List<MaterialPhoto>> materialPhotos,
    required List<NdtJoint> joints,
    required Map<String, List<JointPhoto>> jointPhotos,
  }) async {
    final archive = Archive();
    final mediaFiles = <String, Uint8List>{};
    final relsEntries = <String>[];
    int imgCounter = 1;

    String escXml(String input) => input
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');

    String addPara(String text, {bool bold = false, int sizeHalfPt = 22}) {
      return '<w:p><w:pPr><w:spacing w:before="40" w:after="60"/></w:pPr><w:r><w:rPr>'
          '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/>'
          '${bold ? '<w:b/>' : ''}'
          '<w:sz w:val="$sizeHalfPt"/>'
          '</w:rPr><w:t xml:space="preserve">${escXml(text)}</w:t></w:r></w:p>';
    }

    String addStyledTable(List<List<String>> rows, List<int> colWidthsTwips) {
      final totalWidth = colWidthsTwips.fold<int>(0, (a, b) => a + b);
      final sb = StringBuffer();
      sb.write('<w:tbl><w:tblPr>'
          '<w:tblW w:w="$totalWidth" w:type="dxa"/>'
          '<w:tblLayout w:type="fixed"/>'
          '<w:tblCellMar>'
          '<w:top w:w="70" w:type="dxa"/><w:bottom w:w="70" w:type="dxa"/>'
          '<w:left w:w="100" w:type="dxa"/><w:right w:w="100" w:type="dxa"/>'
          '</w:tblCellMar>'
          '<w:tblBorders>'
          '<w:top w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:bottom w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:left w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:right w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:insideV w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '</w:tblBorders></w:tblPr>');
      sb.write('<w:tblGrid>');
      for (final w in colWidthsTwips) {
        sb.write('<w:gridCol w:w="$w"/>');
      }
      sb.write('</w:tblGrid>');

      for (int r = 0; r < rows.length; r++) {
        final isHeader = r == 0;
        sb.write('<w:tr>');
        for (int c = 0; c < colWidthsTwips.length; c++) {
          final cellText = c < rows[r].length ? rows[r][c] : '';
          final w = colWidthsTwips[c];
          sb.write('<w:tc><w:tcPr><w:tcW w:w="$w" w:type="dxa"/>'
              '${isHeader ? '<w:shd w:val="clear" w:color="auto" w:fill="0F2942"/>' : ''}'
              '</w:tcPr><w:p><w:pPr><w:spacing w:before="20" w:after="20"/></w:pPr><w:r><w:rPr>'
              '<w:rFonts w:ascii="Calibri" w:hAnsi="Calibri"/>'
              '<w:sz w:val="18"/>'
              '${isHeader ? '<w:b/><w:color w:val="FFFFFF"/>' : ''}'
              '</w:rPr><w:t xml:space="preserve">${escXml(cellText)}</w:t></w:r></w:p></w:tc>');
        }
        sb.write('</w:tr>');
      }
      sb.write('</w:tbl>');
      return sb.toString();
    }

    Future<String> buildPhotoCellContent(
        String filePath, String label, String caption) async {
      final norm = await _loadNormalizedJpeg(filePath, maxWidth: 800);
      if (norm == null) {
        return addPara('[$label] File tidak tersedia: $caption',
            sizeHalfPt: 16);
      }

      final idNum = imgCounter++;
      final rId = 'rIdImg$idNum';
      final mediaName = 'media/image$idNum.jpg';
      mediaFiles[mediaName] = norm.bytes;
      relsEntries.add(
          '<Relationship Id="$rId" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="$mediaName"/>');

      // Fit within 2.8 inches wide (2560320 EMU) preserving aspect ratio
      const maxCx = 2560320;
      final ratio = norm.height / norm.width;
      var cx = maxCx;
      var cy = (cx * ratio).round();
      if (cy > 2100000) {
        cy = 2100000;
        cx = (cy / ratio).round();
      }

      final titleP = addPara(label, bold: true, sizeHalfPt: 18);
      final imgP =
          '<w:p><w:pPr><w:jc w:val="center"/></w:pPr><w:r><w:drawing>'
          '<wp:inline distT="0" distB="0" distL="0" distR="0">'
          '<wp:extent cx="$cx" cy="$cy"/>'
          '<wp:effectExtent l="0" t="0" r="0" b="0"/>'
          '<wp:docPr id="$idNum" name="Image $idNum"/>'
          '<wp:cNvGraphicFramePr><a:graphicFrameLocks xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" noChangeAspect="1"/></wp:cNvGraphicFramePr>'
          '<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">'
          '<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
          '<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
          '<pic:nvPicPr><pic:cNvPr id="$idNum" name="$mediaName"/><pic:cNvPicPr/></pic:nvPicPr>'
          '<pic:blipFill><a:blip r:embed="$rId"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
          '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm>'
          '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
          '</pic:pic></a:graphicData></a:graphic>'
          '</wp:inline></w:drawing></w:r></w:p>';
      final capP = addPara(caption, sizeHalfPt: 16);
      return '$titleP$imgP$capP';
    }

    String buildTwoColumnPhotoTable(List<List<String>> cellPairXmls) {
      const colW = 4680; // 2 * 4680 = 9360 twips (~6.5 in printable width)
      final sb = StringBuffer();
      sb.write('<w:tbl><w:tblPr>'
          '<w:tblW w:w="${colW * 2}" w:type="dxa"/>'
          '<w:tblLayout w:type="fixed"/>'
          '<w:tblCellMar>'
          '<w:top w:w="80" w:type="dxa"/><w:bottom w:w="80" w:type="dxa"/>'
          '<w:left w:w="100" w:type="dxa"/><w:right w:w="100" w:type="dxa"/>'
          '</w:tblCellMar>'
          '<w:tblBorders>'
          '<w:top w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:bottom w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:left w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:right w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '<w:insideV w:val="single" w:sz="4" w:space="0" w:color="CBD5E1"/>'
          '</w:tblBorders></w:tblPr>'
          '<w:tblGrid><w:gridCol w:w="$colW"/><w:gridCol w:w="$colW"/></w:tblGrid>');
      for (final pair in cellPairXmls) {
        sb.write('<w:tr>'
            '<w:tc><w:tcPr><w:tcW w:w="$colW" w:type="dxa"/></w:tcPr>${pair[0]}</w:tc>'
            '<w:tc><w:tcPr><w:tcW w:w="$colW" w:type="dxa"/></w:tcPr>${pair[1]}</w:tc>'
            '</w:tr>');
      }
      sb.write('</w:tbl>');
      return sb.toString();
    }

    final body = StringBuffer();
    body.write(addPara(config.companyName, bold: true, sizeHalfPt: 26));
    body.write(addPara(
      config.reportType == 'NDT'
          ? 'NDT LIQUID PENETRANT TEST (PT) REPORT'
          : 'MATERIAL INSPECTION REPORT',
      bold: true,
      sizeHalfPt: 32,
    ));
    body.write(addPara(
      'Report No: ${config.reportNumber} | Doc: ${config.documentNumber} | ${config.revisionNumber}',
      sizeHalfPt: 20,
    ));
    body.write(addStyledTable([
      ['Project Field', 'Details'],
      ['Project Name', project.projectName],
      ['Project Number', project.projectNumber],
      ['Client / Owner', project.clientOwner],
      ['Contractor', project.contractor],
      ['Location', project.projectLocation],
    ], [2800, 6560]));
    body.write(addPara(''));

    if (config.reportType == 'MATERIAL') {
      body.write(
          addPara('MATERIAL INSPECTION LIST', bold: true, sizeHalfPt: 24));
      body.write(addStyledTable([
        [
          'ID',
          'Description',
          'Grade',
          'Doc Qty',
          'Act Qty',
          'Heat No',
          'Status'
        ],
        ...materials.map((m) => [
              m.materialCode,
              m.materialDescription,
              m.materialGrade,
              '${m.documentQuantity} ${m.unit}',
              '${m.actualQuantity} ${m.unit}',
              m.heatNumberActual.isEmpty ? m.heatNumberDoc : m.heatNumberActual,
              m.inspectionStatus,
            ]),
      ], [1000, 2600, 1200, 1000, 1000, 1460, 1100]));
      body.write(addPara(''));
      body.write(addPara('PHOTO DOCUMENTATION', bold: true, sizeHalfPt: 24));

      for (final m in materials) {
        body.write(addPara(
          '${m.materialCode} - ${m.materialDescription} (${m.inspectionStatus})',
          bold: true,
          sizeHalfPt: 21,
        ));
        final photos = materialPhotos[m.id] ?? [];
        if (photos.isEmpty) {
          body.write(addPara('Tidak ada foto.', sizeHalfPt: 18));
          continue;
        }
        final pairs = <List<String>>[];
        for (int i = 0; i < photos.length; i += 2) {
          final left = photos[i];
          final leftXml = await buildPhotoCellContent(
            left.filePath,
            left.category.toUpperCase(),
            left.caption.isEmpty ? left.fileName : left.caption,
          );
          String rightXml = addPara('');
          if (i + 1 < photos.length) {
            final right = photos[i + 1];
            rightXml = await buildPhotoCellContent(
              right.filePath,
              right.category.toUpperCase(),
              right.caption.isEmpty ? right.fileName : right.caption,
            );
          }
          pairs.add([leftXml, rightXml]);
        }
        body.write(buildTwoColumnPhotoTable(pairs));
        body.write(addPara(''));
      }
    } else {
      body.write(
          addPara('NDT JOINT EVALUATION LIST', bold: true, sizeHalfPt: 24));
      body.write(addStyledTable([
        [
          'Joint ID',
          'Joint No',
          'Vessel',
          'Location',
          'Indication',
          'Evaluation',
          'Status'
        ],
        ...joints.map((j) => [
              j.jointCode,
              j.jointNumber,
              j.vesselNumber,
              j.jointLocation,
              j.typeOfIndication,
              j.evaluationResult,
              j.inspectionStatus,
            ]),
      ], [1100, 1100, 1200, 1800, 1460, 1500, 1200]));
      body.write(addPara(''));
      body.write(addPara('BEFORE & AFTER PHOTO DOCUMENTATION',
          bold: true, sizeHalfPt: 24));

      for (final j in joints) {
        body.write(addPara(
          '${j.jointCode} - Joint ${j.jointNumber} (${j.jointLocation})',
          bold: true,
          sizeHalfPt: 21,
        ));
        final photos = jointPhotos[j.id] ?? [];
        final before = photos.where((x) => x.category == 'Before').toList();
        final after = photos.where((x) => x.category == 'After').toList();
        final beforeXml = before.isEmpty
            ? addPara('BEFORE: Tidak ada foto', sizeHalfPt: 18)
            : await buildPhotoCellContent(
                before.first.filePath,
                'BEFORE INSPECTION',
                before.first.caption.isEmpty
                    ? before.first.fileName
                    : before.first.caption,
              );
        final afterXml = after.isEmpty
            ? addPara('AFTER: Tidak ada foto', sizeHalfPt: 18)
            : await buildPhotoCellContent(
                after.first.filePath,
                'AFTER INSPECTION',
                after.first.caption.isEmpty
                    ? after.first.fileName
                    : after.first.caption,
              );
        body.write(buildTwoColumnPhotoTable([
          [beforeXml, afterXml]
        ]));
        body.write(addPara(''));
      }
    }

    final documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
        'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" '
        'xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" '
        'xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
        '<w:body>${body.toString()}<w:sectPr>'
        '<w:pgSz w:w="11906" w:h="16838"/>'
        '<w:pgMar w:top="1008" w:right="1008" w:bottom="1008" w:left="1008"/>'
        '</w:sectPr></w:body></w:document>';

    const contentTypesXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/contenttypes">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-officedocument.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Default Extension="jpg" ContentType="image/jpeg"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '</Types>';

    const rootRelsXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';

    final docRelsXml =
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '${relsEntries.join()}'
        '</Relationships>';

    void addXml(String name, String content) {
      final b = utf8.encode(content);
      archive.addFile(ArchiveFile(name, b.length, b));
    }

    addXml('[Content_Types].xml', contentTypesXml);
    addXml('_rels/.rels', rootRelsXml);
    addXml('word/document.xml', documentXml);
    addXml('word/_rels/document.xml.rels', docRelsXml);
    for (final entry in mediaFiles.entries) {
      archive.addFile(
          ArchiveFile('word/${entry.key}', entry.value.length, entry.value));
    }

    final outDir = await StorageService.instance.getReportOutputDir(
      projectNumber: project.projectNumber,
      projectName: project.projectName,
      format: 'Word',
    );
    final filePath =
        p.join(outDir.path, '${_safeFile(config.reportNumber)}.docx');
    final zipped = ZipEncoder().encode(archive);
    if (zipped != null) {
      await File(filePath).writeAsBytes(zipped);
    }
    return filePath;
  }
}
