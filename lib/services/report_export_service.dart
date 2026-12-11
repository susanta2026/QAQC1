import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../data/models/certificate_model.dart';
import '../data/models/material_model.dart';
import '../data/models/ndt_model.dart';
import '../data/models/project_model.dart';
import '../data/models/report_config_model.dart';
import 'storage_service.dart';

class ReportExportService {
  static final ReportExportService instance = ReportExportService._();
  ReportExportService._();

  String _safeFile(String s) =>
      s.replaceAll(RegExp(r'[^A-Za-z0-9_\-]'), '_');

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
    if (config.companyLogoPath.isNotEmpty &&
        await File(config.companyLogoPath).exists()) {
      companyLogo =
          pw.MemoryImage(await File(config.companyLogoPath).readAsBytes());
    }
    pw.MemoryImage? clientLogo;
    if (config.clientLogoPath.isNotEmpty &&
        await File(config.clientLogoPath).exists()) {
      clientLogo =
          pw.MemoryImage(await File(config.clientLogoPath).readAsBytes());
    }

    pw.MemoryImage? signatureImg;
    if (config.inspectorSignatureBase64.isNotEmpty) {
      signatureImg =
          pw.MemoryImage(base64Decode(config.inspectorSignatureBase64));
    }

    pw.Widget buildHeader(pw.Context ctx) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(bottom: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
              bottom: pw.BorderSide(color: PdfColors.blueGrey800, width: 1)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            if (companyLogo != null)
              pw.Image(companyLogo, height: 28)
            else
              pw.Text(config.companyName,
                  style: pw.TextStyle(
                      fontSize: 9, fontWeight: pw.FontWeight.bold)),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(config.headerText,
                    style: pw.TextStyle(
                        fontSize: 10, fontWeight: pw.FontWeight.bold)),
                pw.Text(
                    'Report No: ${config.reportNumber} | Doc: ${config.documentNumber} | ${config.revisionNumber}',
                    style: const pw.TextStyle(fontSize: 7.5)),
              ],
            ),
            if (clientLogo != null)
              pw.Image(clientLogo, height: 28)
            else
              pw.Text(project.projectNumber,
                  style: pw.TextStyle(
                      fontSize: 9, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      );
    }

    pw.Widget buildFooter(pw.Context ctx) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(top: 6),
        decoration: const pw.BoxDecoration(
          border: pw.Border(
              top: pw.BorderSide(color: PdfColors.grey400, width: 0.5)),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(config.footerText,
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
            if (config.includePageNumbers)
              pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}',
                  style: const pw.TextStyle(
                      fontSize: 8, color: PdfColors.grey700)),
          ],
        ),
      );
    }

    // Cover Page
    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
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
            pw.SizedBox(height: 40),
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
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(config.companyName,
                      style: const pw.TextStyle(
                          color: PdfColors.grey300, fontSize: 12)),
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
              ['Document / Revision', '${config.documentNumber} / ${config.revisionNumber}'],
              ['Generated Date', DateTime.now().toIso8601String().substring(0, 10)],
            ]),
            pw.Spacer(),
            pw.Text('Prepared via Q-Inspect QA/QC Management System',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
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
      final pendingCount = materials.length - acceptCount - rejectCount - holdCount;

      doc.addPage(
        pw.MultiPage(
          pageFormat: pageFormat,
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
            pw.SizedBox(height: 12),
            _pdfSectionTitle('2. Material Identification, Quantity & Heat Verification'),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white),
              headerDecoration:
                  pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
              cellStyle: const pw.TextStyle(fontSize: 7),
              headers: [
                'ID',
                'Item',
                'Description',
                'Grade/Spec',
                'Size',
                'Doc Qty',
                'Act Qty',
                'Heat (Doc/Act)',
                'Heat Verify',
                'Cert No',
                'Status',
              ],
              data: materials
                  .map((m) => [
                        m.materialCode,
                        m.itemNumber,
                        m.materialDescription,
                        '${m.materialGrade} ${m.materialSpecification}'.trim(),
                        m.sizeDimension,
                        '${m.documentQuantity} ${m.unit}',
                        '${m.actualQuantity} ${m.unit}',
                        '${m.heatNumberDoc} / ${m.heatNumberActual}',
                        m.heatVerificationResult,
                        m.certificateNumber,
                        m.inspectionStatus,
                      ])
                  .toList(),
            ),
            pw.SizedBox(height: 14),
            _pdfSectionTitle('3. Material Certificate Summary'),
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white),
              headerDecoration:
                  pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
              cellStyle: const pw.TextStyle(fontSize: 7),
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
                        '${c.materialGrade} ${c.materialSpecification}',
                        c.manufacturer,
                        c.tensileStrength,
                        c.yieldStrength,
                        c.elongation,
                      ])
                  .toList(),
            ),
            pw.SizedBox(height: 16),
            _pdfSectionTitle('4. Physical Condition & Photo Documentation by Material ID'),
            ..._buildMaterialPhotoPdfBlocks(materials, materialPhotos, config),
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
          header: buildHeader,
          footer: buildFooter,
          build: (ctx) {
            final widgets = <pw.Widget>[];
            for (final ndt in ndtInspections) {
              final joints = ndtJoints[ndt.id] ?? [];
              widgets.add(_pdfSectionTitle(
                  'Equipment: ${ndt.equipmentName} (${ndt.vesselNumber})'));
              widgets.add(_pdfInfoTable([
                ['Equipment No / Vessel No', '${ndt.equipmentNumber} / ${ndt.vesselNumber}'],
                ['Inspection Date / Location', '${ndt.inspectionDate} / ${ndt.inspectionLocation}'],
                ['Applicable Standard', ndt.inspectionStandard],
                ['Inspection Procedure', ndt.inspectionProcedure],
                ['Material Spec / Welding Process', '${ndt.materialSpecification} / ${ndt.weldingProcess}'],
                ['Penetrant / Batch', '${ndt.penetrantType} (${ndt.penetrantBatchNumber})'],
                ['Developer / Batch', '${ndt.developerType} (${ndt.developerBatchNumber})'],
                ['Cleaner / Batch', '${ndt.cleanerType} (${ndt.cleanerBatchNumber})'],
                ['Temp (Ambient / Surface)', '${ndt.ambientTemperature} / ${ndt.surfaceTemperature}'],
                ['Dwell / Development Time', '${ndt.dwellTime} / ${ndt.developmentTime}'],
                ['Inspector / Qualification', '${ndt.inspectorName} (${ndt.inspectorQualification})'],
              ]));
              widgets.add(pw.SizedBox(height: 10));
              widgets.add(pw.TableHelper.fromTextArray(
                headerStyle: pw.TextStyle(
                    fontSize: 7.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.white),
                headerDecoration:
                    pw.BoxDecoration(color: PdfColor.fromHex('#0F2942')),
                cellStyle: const pw.TextStyle(fontSize: 7),
                headers: [
                  'No',
                  'Joint ID',
                  'Joint No',
                  'Location',
                  'Weld Type',
                  'Indication',
                  'Relevance',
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
                          j.indicationRelevance,
                          j.evaluationResult,
                          j.inspectionStatus,
                          j.remarks,
                        ])
                    .toList(),
              ));
              widgets.add(pw.SizedBox(height: 12));
              widgets.add(_pdfSectionTitle('Before & After Inspection Photos'));
              for (final j in joints) {
                final photos = jointPhotos[j.id] ?? [];
                final before = photos.where((x) => x.category == 'Before').toList();
                final after = photos.where((x) => x.category == 'After').toList();
                widgets.add(pw.Text(
                    '${j.jointCode} - Joint ${j.jointNumber} (${j.jointLocation})',
                    style: pw.TextStyle(
                        fontSize: 9, fontWeight: pw.FontWeight.bold)));
                widgets.add(pw.SizedBox(height: 4));
                widgets.add(pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(
                      child: _pdfJointSideColumn('BEFORE INSPECTION', before, config),
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: _pdfJointSideColumn('AFTER INSPECTION', after, config),
                    ),
                  ],
                ));
                widgets.add(pw.SizedBox(height: 10));
              }
            }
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
    final filePath = p.join(outDir.path, '${_safeFile(config.reportNumber)}.pdf');
    await File(filePath).writeAsBytes(await doc.save());
    return filePath;
  }

  List<pw.Widget> _buildMaterialPhotoPdfBlocks(
    List<MaterialItem> materials,
    Map<String, List<MaterialPhoto>> materialPhotos,
    ReportConfig config,
  ) {
    final blocks = <pw.Widget>[];
    final imgHeight = config.photoSize == 'Large'
        ? 150.0
        : (config.photoSize == 'Small' ? 85.0 : 115.0);

    for (final m in materials) {
      final photos = materialPhotos[m.id] ?? [];
      blocks.add(pw.Container(
        margin: const pw.EdgeInsets.only(top: 8, bottom: 4),
        padding: const pw.EdgeInsets.all(6),
        color: PdfColors.grey200,
        child: pw.Text(
          '${m.materialCode} | ${m.materialDescription} | Heat: ${m.heatNumberActual} | Status: ${m.inspectionStatus}',
          style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold),
        ),
      ));
      if (photos.isEmpty) {
        blocks.add(pw.Text('No photos attached.',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)));
        continue;
      }
      blocks.add(pw.Wrap(
        spacing: 8,
        runSpacing: 8,
        children: photos.map((ph) {
          final file = File(ph.filePath);
          if (!file.existsSync()) {
            return pw.Container(
              width: 150,
              padding: const pw.EdgeInsets.all(6),
              decoration: pw.BoxDecoration(border: pw.Border.all()),
              child: pw.Text('[Missing file: ${ph.fileName}]',
                  style: const pw.TextStyle(fontSize: 7)),
            );
          }
          final bytes = file.readAsBytesSync();
          return pw.Container(
            width: config.photosPerPage <= 2 ? 230 : 160,
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(ph.category.toUpperCase(),
                    style: pw.TextStyle(
                        fontSize: 7, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 3),
                pw.Image(pw.MemoryImage(bytes),
                    height: imgHeight, fit: pw.BoxFit.contain),
                if (config.showPhotoCaptions) ...[
                  pw.SizedBox(height: 3),
                  pw.Text(
                    ph.caption.isEmpty ? ph.fileName : ph.caption,
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ));
    }
    return blocks;
  }

  pw.Widget _pdfJointSideColumn(
      String title, List<JointPhoto> photos, ReportConfig config) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(6),
      decoration:
          pw.BoxDecoration(border: pw.Border.all(color: PdfColors.grey400)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(title,
              style:
                  pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          if (photos.isEmpty)
            pw.Text('No photo recorded',
                style:
                    const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600))
          else
            ...photos.map((ph) {
              final f = File(ph.filePath);
              if (!f.existsSync()) {
                return pw.Text('[Missing: ${ph.fileName}]',
                    style: const pw.TextStyle(fontSize: 7));
              }
              return pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Image(pw.MemoryImage(f.readAsBytesSync()),
                      height: 110, fit: pw.BoxFit.contain),
                  if (config.showPhotoCaptions)
                    pw.Text(ph.caption.isEmpty ? ph.timestamp : ph.caption,
                        style: const pw.TextStyle(fontSize: 7)),
                  pw.SizedBox(height: 4),
                ],
              );
            }),
        ],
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
              color: PdfColor.fromHex('#0F2942')),
        ),
      );

  pw.Widget _pdfInfoTable(List<List<String>> rows) {
    return pw.TableHelper.fromTextArray(
      cellStyle: const pw.TextStyle(fontSize: 8.5),
      border: pw.TableBorder.all(color: PdfColors.grey300),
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
      border: pw.TableBorder.all(color: PdfColors.grey400),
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
                  pw.SizedBox(height: 8),
                  if (signatureImg != null)
                    pw.Image(signatureImg, height: 40)
                  else
                    pw.SizedBox(height: 40),
                  pw.Text('Date: ${DateTime.now().toIso8601String().substring(0, 10)}',
                      style: const pw.TextStyle(fontSize: 7.5)),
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
                  pw.SizedBox(height: 40),
                  pw.Text(
                      config.approvalName.isEmpty
                          ? config.approvalTitle
                          : '${config.approvalName} (${config.approvalTitle})',
                      style: const pw.TextStyle(fontSize: 7.5)),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ===========================================================================
  // 2. EXCEL (.XLSX) EXPORT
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

    summary.appendRow([TextCellValue('Q-INSPECT QA/QC REPORT SUMMARY')]);
    summary.appendRow([TextCellValue('Project'), TextCellValue('${project.projectNumber} - ${project.projectName}')]);
    summary.appendRow([TextCellValue('Client / Owner'), TextCellValue(project.clientOwner)]);
    summary.appendRow([TextCellValue('Report Number'), TextCellValue(config.reportNumber)]);
    summary.appendRow([TextCellValue('Total Materials'), IntCellValue(materials.length)]);
    summary.appendRow([TextCellValue('Total NDT Joints'), IntCellValue(joints.length)]);

    // Material Inspection Sheet
    final matSheet = excel['Material Inspection'];
    matSheet.appendRow([
      TextCellValue('Material ID'),
      TextCellValue('Item No'),
      TextCellValue('Description'),
      TextCellValue('Type'),
      TextCellValue('Grade'),
      TextCellValue('Specification'),
      TextCellValue('Size'),
      TextCellValue('Doc Qty'),
      TextCellValue('Actual Qty'),
      TextCellValue('Diff'),
      TextCellValue('Unit'),
      TextCellValue('Heat (Doc)'),
      TextCellValue('Heat (Actual)'),
      TextCellValue('Heat Verification'),
      TextCellValue('Cert No'),
      TextCellValue('Status'),
      TextCellValue('Remarks'),
    ]);
    for (final m in materials) {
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
    }

    // Physical Checklist Sheet
    final chkSheet = excel['Material Checklist'];
    chkSheet.appendRow([
      TextCellValue('Material ID'),
      TextCellValue('Checklist Item'),
      TextCellValue('Result'),
      TextCellValue('Remarks'),
    ]);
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
    ndtSheet.appendRow([
      TextCellValue('No'),
      TextCellValue('Joint ID'),
      TextCellValue('Vessel No'),
      TextCellValue('Joint No'),
      TextCellValue('Location'),
      TextCellValue('Weld Type'),
      TextCellValue('Material Spec'),
      TextCellValue('Indication Type'),
      TextCellValue('Relevance'),
      TextCellValue('Evaluation'),
      TextCellValue('Status'),
      TextCellValue('Remarks'),
    ]);
    for (final j in joints) {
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
  // 3. WORD (.DOCX) EDITABLE EXPORT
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
      return '<w:p><w:r><w:rPr>'
          '${bold ? '<w:b/>' : ''}'
          '<w:sz w:val="$sizeHalfPt"/>'
          '</w:rPr><w:t xml:space="preserve">${escXml(text)}</w:t></w:r></w:p>';
    }

    String addTable(List<List<String>> rows) {
      final sb = StringBuffer();
      sb.write('<w:tbl><w:tblPr>'
          '<w:tblBorders>'
          '<w:top w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>'
          '<w:bottom w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>'
          '<w:left w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>'
          '<w:right w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>'
          '<w:insideH w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>'
          '<w:insideV w:val="single" w:sz="4" w:space="0" w:color="CCCCCC"/>'
          '</w:tblBorders></w:tblPr>');
      for (int r = 0; r < rows.length; r++) {
        sb.write('<w:tr>');
        for (final cell in rows[r]) {
          sb.write('<w:tc><w:p><w:r>'
              '${r == 0 ? '<w:rPr><w:b/></w:rPr>' : ''}'
              '<w:t xml:space="preserve">${escXml(cell)}</w:t>'
              '</w:r></w:p></w:tc>');
        }
        sb.write('</w:tr>');
      }
      sb.write('</w:tbl>');
      return sb.toString();
    }

    String addEmbeddedImage(String filePath, String caption) {
      final f = File(filePath);
      if (!f.existsSync()) return addPara('[Missing photo: $caption]');
      final bytes = f.readAsBytesSync();
      final rId = 'rIdImg$imgCounter';
      final mediaName = 'media/image$imgCounter.jpg';
      imgCounter++;
      mediaFiles[mediaName] = bytes;
      relsEntries.add(
          '<Relationship Id="$rId" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="$mediaName"/>');

      // 4.5 inches x 3.0 inches in EMUs (1 inch = 914400 EMU)
      const cx = 4114800;
      const cy = 2743200;
      return '<w:p><w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0">'
          '<wp:extent cx="$cx" cy="$cy"/>'
          '<wp:docPr id="$imgCounter" name="Image $imgCounter"/>'
          '<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main">'
          '<a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">'
          '<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture">'
          '<pic:nvPicPr><pic:cNvPr id="$imgCounter" name="$mediaName"/><pic:cNvPicPr/></pic:nvPicPr>'
          '<pic:blipFill><a:blip r:embed="$rId"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>'
          '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="$cx" cy="$cy"/></a:xfrm>'
          '<a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>'
          '</pic:pic></a:graphicData></a:graphic>'
          '</wp:inline></w:drawing></w:r></w:p>${addPara(caption, sizeHalfPt: 18)}';
    }

    final body = StringBuffer();
    body.write(addPara(config.companyName, bold: true, sizeHalfPt: 28));
    body.write(addPara(
        config.reportType == 'NDT'
            ? 'NDT LIQUID PENETRANT TEST REPORT'
            : 'MATERIAL INSPECTION REPORT',
        bold: true,
        sizeHalfPt: 32));
    body.write(addPara('Report No: ${config.reportNumber} | Doc: ${config.documentNumber} | ${config.revisionNumber}'));
    body.write(addTable([
      ['Field', 'Value'],
      ['Project Name', project.projectName],
      ['Project Number', project.projectNumber],
      ['Client / Owner', project.clientOwner],
      ['Contractor', project.contractor],
      ['Location', project.projectLocation],
    ]));
    body.write(addPara(''));

    if (config.reportType == 'MATERIAL') {
      body.write(addPara('MATERIAL INSPECTION LIST', bold: true, sizeHalfPt: 24));
      body.write(addTable([
        ['ID', 'Description', 'Grade', 'Doc Qty', 'Act Qty', 'Heat No', 'Status'],
        ...materials.map((m) => [
              m.materialCode,
              m.materialDescription,
              m.materialGrade,
              '${m.documentQuantity} ${m.unit}',
              '${m.actualQuantity} ${m.unit}',
              m.heatNumberActual,
              m.inspectionStatus,
            ]),
      ]));
      body.write(addPara('PHOTO DOCUMENTATION', bold: true, sizeHalfPt: 24));
      for (final m in materials) {
        body.write(addPara('${m.materialCode} - ${m.materialDescription}', bold: true));
        for (final ph in (materialPhotos[m.id] ?? [])) {
          body.write(addEmbeddedImage(
              ph.filePath, '${ph.category}: ${ph.caption.isEmpty ? ph.fileName : ph.caption}'));
        }
      }
    } else {
      body.write(addPara('NDT JOINT EVALUATION LIST', bold: true, sizeHalfPt: 24));
      body.write(addTable([
        ['Joint ID', 'Joint No', 'Vessel', 'Location', 'Indication', 'Evaluation', 'Status'],
        ...joints.map((j) => [
              j.jointCode,
              j.jointNumber,
              j.vesselNumber,
              j.jointLocation,
              j.typeOfIndication,
              j.evaluationResult,
              j.inspectionStatus,
            ]),
      ]));
      body.write(addPara('BEFORE & AFTER PHOTO DOCUMENTATION', bold: true, sizeHalfPt: 24));
      for (final j in joints) {
        body.write(addPara('${j.jointCode} - Joint ${j.jointNumber}', bold: true));
        for (final ph in (jointPhotos[j.id] ?? [])) {
          body.write(addEmbeddedImage(
              ph.filePath, '${ph.category.toUpperCase()}: ${ph.caption.isEmpty ? ph.fileName : ph.caption}'));
        }
      }
    }

    final documentXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" '
        'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" '
        'xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">'
        '<w:body>${body.toString()}<w:sectPr/></w:body></w:document>';

    const contentTypesXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/contenttypes">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Default Extension="jpg" ContentType="image/jpeg"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '</Types>';

    const rootRelsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/>'
        '</Relationships>';

    final docRelsXml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>'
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
      archive.addFile(ArchiveFile('word/${entry.key}', entry.value.length, entry.value));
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
