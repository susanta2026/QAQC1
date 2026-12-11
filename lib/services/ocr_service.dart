import 'dart:io';
import 'dart:typed_data';
import 'package:archive/archive.dart';
import 'package:csv/csv.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

class ExtractedMaterialRow {
  String itemNumber;
  String materialDescription;
  String materialType;
  String materialGrade;
  String materialSpecification;
  String sizeDimension;
  double quantity;
  String unit;
  String heatNumber;
  String certificateNumber;
  String drawingNumber;
  String poNumber;
  String remarks;
  bool lowConfidence;
  bool markedUnreadable;

  ExtractedMaterialRow({
    this.itemNumber = '',
    this.materialDescription = '',
    this.materialType = '',
    this.materialGrade = '',
    this.materialSpecification = '',
    this.sizeDimension = '',
    this.quantity = 0,
    this.unit = 'PCS',
    this.heatNumber = '',
    this.certificateNumber = '',
    this.drawingNumber = '',
    this.poNumber = '',
    this.remarks = '',
    this.lowConfidence = false,
    this.markedUnreadable = false,
  });
}

class OcrMtcResult {
  final String certificateNumber;
  final String manufacturer;
  final String heatNumber;
  final String materialGrade;
  final String materialSpecification;
  final String tensileStrength;
  final String yieldStrength;
  final String elongation;
  final String hardness;
  final String rawText;

  const OcrMtcResult({
    this.certificateNumber = '',
    this.manufacturer = '',
    this.heatNumber = '',
    this.materialGrade = '',
    this.materialSpecification = '',
    this.tensileStrength = '',
    this.yieldStrength = '',
    this.elongation = '',
    this.hardness = '',
    this.rawText = '',
  });
}

class OcrService {
  static final OcrService instance = OcrService._();
  OcrService._();

  Future<List<ExtractedMaterialRow>> extractMaterialListFromFile(
      String filePath) async {
    final ext = p.extension(filePath).toLowerCase();
    if (ext == '.xlsx' || ext == '.xls') {
      return _extractFromExcel(filePath);
    } else if (ext == '.docx') {
      return _extractFromDocx(filePath);
    } else if (ext == '.csv') {
      return _extractFromCsv(filePath);
    } else if (ext == '.jpg' || ext == '.jpeg' || ext == '.png') {
      return _extractFromImageOcr(filePath);
    } else if (ext == '.pdf') {
      // On-device PDF text/table extraction fallback: notify user to review or convert pages
      return [
        ExtractedMaterialRow(
          itemNumber: '1',
          materialDescription:
              'PDF Imported: ${p.basename(filePath)} (Verify or add rows manually)',
          lowConfidence: true,
          remarks: 'PDF multi-page OCR requires image conversion or manual verification',
        ),
      ];
    }
    return [];
  }

  Future<List<ExtractedMaterialRow>> _extractFromImageOcr(
      String imagePath) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return [
        ExtractedMaterialRow(
          itemNumber: '1',
          materialDescription:
              'Image loaded (${p.basename(imagePath)}) - On-device MLKit OCR runs on Android/iOS; enter or paste rows on Desktop.',
          lowConfidence: true,
        ),
      ];
    }

    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(inputImage);
      return parseLinesToMaterialRows(recognized.text.split('\n'));
    } finally {
      await recognizer.close();
    }
  }

  Future<String> recognizeRawTextFromImage(String imagePath) async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) {
      return 'OCR text recognition is available on Android/iOS devices. On Desktop, please enter MTC values manually.';
    }
    final inputImage = InputImage.fromFilePath(imagePath);
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(inputImage);
      return recognized.text;
    } finally {
      await recognizer.close();
    }
  }

  Future<OcrMtcResult> extractMtcFromImage(String imagePath) async {
    final raw = await recognizeRawTextFromImage(imagePath);
    return parseMtcText(raw);
  }

  OcrMtcResult parseMtcText(String text) {
    String matchField(RegExp regex) {
      final m = regex.firstMatch(text);
      return m != null ? (m.group(1) ?? '').trim() : '';
    }

    return OcrMtcResult(
      certificateNumber: matchField(
          RegExp(r'(?:Cert(?:ificate)?\s*(?:No|Number|#)[:\.\s]*)([A-Z0-9\-\/]+)',
              caseSensitive: false)),
      heatNumber: matchField(
          RegExp(r'(?:Heat\s*(?:No|Number|#)[:\.\s]*)([A-Z0-9\-]+)',
              caseSensitive: false)),
      materialGrade: matchField(
          RegExp(r'(?:Grade|Material\s*Grade)[:\.\s]*([A-Z0-9\-\s]{2,20})',
              caseSensitive: false)),
      materialSpecification: matchField(
          RegExp(r'(?:Spec(?:ification)?|Standard)[:\.\s]*(ASTM\s*[A-Z0-9\-]+|ASME\s*[A-Z0-9\-]+|API\s*[A-Z0-9\-]+)',
              caseSensitive: false)),
      tensileStrength: matchField(
          RegExp(r'(?:Tensile\s*Strength|UTS)[:\.\s]*([0-9\.,]+\s*(?:MPa|ksi|N/mm2)?)',
              caseSensitive: false)),
      yieldStrength: matchField(
          RegExp(r'(?:Yield\s*Strength|YS)[:\.\s]*([0-9\.,]+\s*(?:MPa|ksi|N/mm2)?)',
              caseSensitive: false)),
      elongation: matchField(
          RegExp(r'(?:Elongation|EL)[:\.\s]*([0-9\.,]+\s*%?)',
              caseSensitive: false)),
      hardness: matchField(
          RegExp(r'(?:Hardness|HB|HRC)[:\.\s]*([0-9\.,]+\s*(?:HB|HRC|HV)?)',
              caseSensitive: false)),
      rawText: text,
    );
  }

  List<ExtractedMaterialRow> parseLinesToMaterialRows(List<String> lines) {
    final rows = <ExtractedMaterialRow>[];
    int seq = 1;
    final gradeRegex =
        RegExp(r'\b(SA[-\s]?\d+[A-Z0-9\-]*|A\d+[A-Z0-9\-]*|SS\s?3\d{2}[A-Z]?|API\s?5L\s?[A-Z0-9]+)\b', caseSensitive: false);
    final qtyRegex = RegExp(r'\b(\d+(?:\.\d+)?)\s*(PCS|PC|EA|M|MM|SET|LENGTH|KG|SHT|UNIT)\b', caseSensitive: false);
    final heatRegex = RegExp(r'\b(?:HT|HEAT)[:\s#-]*([A-Z0-9\-]{4,})\b', caseSensitive: false);

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.length < 4) continue;
      if (line.toLowerCase().contains('description') &&
          line.toLowerCase().contains('qty')) {
        continue; // skip header line
      }

      final parts = line.split(RegExp(r'\t|\s{2,}|\|')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      if (parts.length >= 3) {
        final qtyMatch = qtyRegex.firstMatch(line);
        final gradeMatch = gradeRegex.firstMatch(line);
        final heatMatch = heatRegex.firstMatch(line);
        rows.add(ExtractedMaterialRow(
          itemNumber: parts.first.length <= 6 ? parts.first : '$seq',
          materialDescription: parts.length > 1 ? parts[1] : line,
          materialGrade: gradeMatch?.group(0) ?? '',
          quantity: double.tryParse(qtyMatch?.group(1) ?? '') ?? 1,
          unit: (qtyMatch?.group(2) ?? 'PCS').toUpperCase(),
          heatNumber: heatMatch?.group(1) ?? '',
          lowConfidence: gradeMatch == null && qtyMatch == null,
        ));
        seq++;
      } else if (gradeRegex.hasMatch(line) || qtyRegex.hasMatch(line)) {
        final qtyMatch = qtyRegex.firstMatch(line);
        final gradeMatch = gradeRegex.firstMatch(line);
        final heatMatch = heatRegex.firstMatch(line);
        rows.add(ExtractedMaterialRow(
          itemNumber: '$seq',
          materialDescription: line,
          materialGrade: gradeMatch?.group(0) ?? '',
          quantity: double.tryParse(qtyMatch?.group(1) ?? '') ?? 1,
          unit: (qtyMatch?.group(2) ?? 'PCS').toUpperCase(),
          heatNumber: heatMatch?.group(1) ?? '',
          lowConfidence: true,
        ));
        seq++;
      }
    }
    return rows;
  }

  Future<List<ExtractedMaterialRow>> _extractFromExcel(String path) async {
    final Uint8List bytes = await File(path).readAsBytes();
    final excel = Excel.decodeBytes(bytes);
    final results = <ExtractedMaterialRow>[];

    for (final sheetName in excel.tables.keys) {
      final sheet = excel.tables[sheetName];
      if (sheet == null || sheet.rows.isEmpty) continue;

      final headerRow = sheet.rows.first
          .map((c) => (c?.value?.toString() ?? '').toLowerCase().trim())
          .toList();

      int colIndex(List<String> keywords) {
        for (int i = 0; i < headerRow.length; i++) {
          for (final kw in keywords) {
            if (headerRow[i].contains(kw)) return i;
          }
        }
        return -1;
      }

      final idxItem = colIndex(['item', 'no']);
      final idxDesc = colIndex(['desc', 'material', 'name']);
      final idxType = colIndex(['type']);
      final idxGrade = colIndex(['grade']);
      final idxSpec = colIndex(['spec', 'standard']);
      final idxSize = colIndex(['size', 'dim']);
      final idxQty = colIndex(['qty', 'quantity']);
      final idxUnit = colIndex(['unit', 'uom']);
      final idxHeat = colIndex(['heat']);
      final idxCert = colIndex(['cert', 'mtc']);
      final idxDwg = colIndex(['dwg', 'drawing']);
      final idxPo = colIndex(['po', 'purchase']);
      final idxRem = colIndex(['remark', 'note']);

      final startRow = (idxDesc != -1 || idxQty != -1) ? 1 : 0;
      for (int r = startRow; r < sheet.rows.length; r++) {
        final row = sheet.rows[r];
        String cellAt(int idx) {
          if (idx < 0 || idx >= row.length) return '';
          return (row[idx]?.value?.toString() ?? '').trim();
        }

        final desc = idxDesc >= 0 ? cellAt(idxDesc) : cellAt(1);
        if (desc.isEmpty && cellAt(0).isEmpty) continue;

        final qtyVal = double.tryParse(
                (idxQty >= 0 ? cellAt(idxQty) : '0').replaceAll(',', '')) ??
            0;

        results.add(ExtractedMaterialRow(
          itemNumber: idxItem >= 0 ? cellAt(idxItem) : '${results.length + 1}',
          materialDescription: desc,
          materialType: cellAt(idxType),
          materialGrade: cellAt(idxGrade),
          materialSpecification: cellAt(idxSpec),
          sizeDimension: cellAt(idxSize),
          quantity: qtyVal,
          unit: cellAt(idxUnit).isEmpty ? 'PCS' : cellAt(idxUnit),
          heatNumber: cellAt(idxHeat),
          certificateNumber: cellAt(idxCert),
          drawingNumber: cellAt(idxDwg),
          poNumber: cellAt(idxPo),
          remarks: cellAt(idxRem),
          lowConfidence: desc.isEmpty || qtyVal <= 0,
        ));
      }
    }
    return results;
  }

  Future<List<ExtractedMaterialRow>> _extractFromDocx(String path) async {
    final bytes = await File(path).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    final docFile = archive.findFile('word/document.xml');
    if (docFile == null) return [];

    final xmlStr = String.fromCharCodes(docFile.content as List<int>);
    final doc = XmlDocument.parse(xmlStr);
    final rows = <ExtractedMaterialRow>[];

    for (final tr in doc.findAllElements('w:tr')) {
      final cells = tr.findAllElements('w:tc').map((tc) {
        return tc.findAllElements('w:t').map((t) => t.innerText).join().trim();
      }).toList();

      if (cells.isEmpty || cells.every((c) => c.isEmpty)) continue;
      if (cells.first.toLowerCase().contains('item') ||
          cells.join(' ').toLowerCase().contains('description')) {
        continue;
      }

      rows.add(ExtractedMaterialRow(
        itemNumber: cells.isNotEmpty ? cells[0] : '${rows.length + 1}',
        materialDescription: cells.length > 1 ? cells[1] : '',
        materialGrade: cells.length > 2 ? cells[2] : '',
        sizeDimension: cells.length > 3 ? cells[3] : '',
        quantity: cells.length > 4 ? (double.tryParse(cells[4]) ?? 0) : 0,
        unit: cells.length > 5 && cells[5].isNotEmpty ? cells[5] : 'PCS',
        heatNumber: cells.length > 6 ? cells[6] : '',
        lowConfidence: cells.length < 3,
      ));
    }
    return rows;
  }

  Future<List<ExtractedMaterialRow>> _extractFromCsv(String path) async {
    final raw = await File(path).readAsString();
    final csvRows = const CsvToListConverter().convert(raw);
    if (csvRows.isEmpty) return [];
    final results = <ExtractedMaterialRow>[];
    for (int i = 1; i < csvRows.length; i++) {
      final r = csvRows[i];
      if (r.isEmpty) continue;
      results.add(ExtractedMaterialRow(
        itemNumber: r.isNotEmpty ? r[0].toString() : '$i',
        materialDescription: r.length > 1 ? r[1].toString() : '',
        materialGrade: r.length > 2 ? r[2].toString() : '',
        sizeDimension: r.length > 3 ? r[3].toString() : '',
        quantity: r.length > 4 ? (double.tryParse(r[4].toString()) ?? 0) : 0,
        unit: r.length > 5 ? r[5].toString() : 'PCS',
        heatNumber: r.length > 6 ? r[6].toString() : '',
        lowConfidence: r.length < 3,
      ));
    }
    return results;
  }
}
