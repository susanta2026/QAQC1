import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:q_inspect/core/constants/app_constants.dart';
import 'package:q_inspect/core/utils/id_generator.dart';
import 'package:q_inspect/data/database/database_helper.dart';
import 'package:q_inspect/data/models/material_model.dart';
import 'package:q_inspect/data/models/project_model.dart';
import 'package:q_inspect/data/repositories/q_inspect_repository.dart';
import 'package:q_inspect/services/ocr_service.dart';

void main() {
  sqfliteFfiInit();

  test('ID Generator produces formatted Material, Joint, and Report numbers', () {
    expect(IdGenerator.formatMaterialCode(1), 'MAT-001');
    expect(IdGenerator.formatJointCode(12), 'JNT-012');
    final rpt = IdGenerator.formatReportNumber('PRJ-2026', 'PT', 3);
    expect(rpt.startsWith('QI-PRJ-2026-PT-'), true);
    expect(rpt.endsWith('-003'), true);
  });

  test('MaterialItem calculates quantity difference and mismatch flag', () {
    final now = IdGenerator.nowIso();
    final item = MaterialItem(
      id: 'm1',
      projectId: 'p1',
      materialCode: 'MAT-001',
      documentQuantity: 10,
      actualQuantity: 8,
      createdAt: now,
      updatedAt: now,
    );
    expect(item.quantityDifference, -2);
    expect(item.hasQuantityMismatch, true);
  });

  test('OCR line parser & MTC parser extract Heat, Grade, and Qty', () {
    final rows = OcrService.instance.parseLinesToMaterialRows([
      '1  Seamless Pipe SA-106 Gr.B  12 PCS  HEAT: H99812',
    ]);
    expect(rows.length, 1);
    expect(rows.first.quantity, 12);
    expect(rows.first.heatNumber, 'H99812');

    final mtc = OcrService.instance.parseMtcText(
      'Certificate No: MTC-2026-88\nHeat Number: HT-4410\nGrade: SA-516-70\nTensile Strength: 510 MPa',
    );
    expect(mtc.certificateNumber, 'MTC-2026-88');
    expect(mtc.heatNumber, 'HT-4410');
    expect(mtc.tensileStrength, '510 MPa');
  });

  test('SQLite repository isolates materials per project', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    await db.execute('PRAGMA foreign_keys = ON');
    await DatabaseHelper.instance.initForTesting(db);

    final repo = QInspectRepository(dbHelper: DatabaseHelper.instance);
    final now = IdGenerator.nowIso();

    final p1 = ProjectModel(
        id: 'p1', projectName: 'Alpha', projectNumber: 'P-01', createdAt: now, updatedAt: now);
    final p2 = ProjectModel(
        id: 'p2', projectName: 'Beta', projectNumber: 'P-02', createdAt: now, updatedAt: now);
    await repo.saveProject(p1);
    await repo.saveProject(p2);

    await repo.saveMaterial(MaterialItem(
      id: 'm1',
      projectId: 'p1',
      materialCode: 'MAT-001',
      materialDescription: 'Flange WN 6"',
      inspectionStatus: AppConstants.statusAccept,
      createdAt: now,
      updatedAt: now,
    ));

    expect((await repo.getMaterialsForProject('p1')).length, 1);
    expect((await repo.getMaterialsForProject('p2')).length, 0);

    await DatabaseHelper.instance.close();
  });
}
