import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/project_model.dart';
import '../models/material_model.dart';
import '../models/ndt_model.dart';
import '../models/certificate_model.dart';
import '../models/report_config_model.dart';
import '../models/audit_models.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/id_generator.dart';

class QInspectRepository {
  final DatabaseHelper _dbHelper;

  QInspectRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  Future<Database> get _db => _dbHelper.database;

  // ---------------- PROJECTS ----------------
  Future<List<ProjectModel>> getProjects({bool includeArchived = true}) async {
    final db = await _db;
    final rows = await db.query(
      'projects',
      where: includeArchived ? null : 'is_archived = 0',
      orderBy: 'updated_at DESC',
    );
    return rows.map(ProjectModel.fromMap).toList();
  }

  Future<void> saveProject(ProjectModel project, {String actor = 'Inspector'}) async {
    final db = await _db;
    final existing =
        await db.query('projects', where: 'id = ?', whereArgs: [project.id]);
    await db.insert('projects', project.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await logChange(
      projectId: project.id,
      entityType: 'Project',
      entityId: project.id,
      action: existing.isEmpty ? 'CREATE' : 'UPDATE',
      summary: '${project.projectNumber} - ${project.projectName}',
      performedBy: actor,
    );
  }

  Future<void> deleteProject(String projectId, {String actor = 'Inspector'}) async {
    final db = await _db;
    await db.delete('projects', where: 'id = ?', whereArgs: [projectId]);
    await logChange(
      projectId: projectId,
      entityType: 'Project',
      entityId: projectId,
      action: 'DELETE',
      summary: 'Deleted project $projectId',
      performedBy: actor,
    );
  }

  Future<ProjectModel> duplicateProject(ProjectModel source) async {
    final now = IdGenerator.nowIso();
    final copy = source.copyWith(
      id: IdGenerator.newUuid(),
      projectName: '${source.projectName} (Copy)',
      projectNumber: '${source.projectNumber}-COPY',
      isArchived: false,
      createdAt: now,
      updatedAt: now,
    );
    await saveProject(copy);
    return copy;
  }

  // ---------------- MATERIALS ----------------
  Future<List<MaterialItem>> getMaterialsForProject(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'material_items',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'material_code ASC',
    );
    return rows.map(MaterialItem.fromMap).toList();
  }

  Future<List<MaterialItem>> getAllMaterials() async {
    final db = await _db;
    final rows = await db.query('material_items', orderBy: 'updated_at DESC');
    return rows.map(MaterialItem.fromMap).toList();
  }

  Future<String> nextMaterialCode(String projectId) async {
    final db = await _db;
    final count = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM material_items WHERE project_id = ?',
            [projectId])) ??
        0;
    return IdGenerator.formatMaterialCode(count + 1);
  }

  Future<void> saveMaterial(MaterialItem item, {String actor = 'Inspector'}) async {
    final db = await _db;
    final existing =
        await db.query('material_items', where: 'id = ?', whereArgs: [item.id]);
    await db.insert('material_items', item.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await logChange(
      projectId: item.projectId,
      entityType: 'Material',
      entityId: item.id,
      action: existing.isEmpty ? 'CREATE' : 'UPDATE',
      summary: '${item.materialCode} (${item.inspectionStatus})',
      performedBy: actor,
    );
  }

  Future<void> deleteMaterial(String materialId, String projectId) async {
    final db = await _db;
    await db.delete('material_items', where: 'id = ?', whereArgs: [materialId]);
    await logChange(
      projectId: projectId,
      entityType: 'Material',
      entityId: materialId,
      action: 'DELETE',
      summary: 'Deleted material $materialId',
      performedBy: 'Inspector',
    );
  }

  // ---------------- MATERIAL PHOTOS ----------------
  Future<List<MaterialPhoto>> getMaterialPhotos(String materialId) async {
    final db = await _db;
    final rows = await db.query(
      'material_photos',
      where: 'material_id = ?',
      whereArgs: [materialId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(MaterialPhoto.fromMap).toList();
  }

  Future<List<MaterialPhoto>> getProjectMaterialPhotos(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'material_photos',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(MaterialPhoto.fromMap).toList();
  }

  Future<void> saveMaterialPhoto(MaterialPhoto photo) async {
    final db = await _db;
    await db.insert('material_photos', photo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteMaterialPhoto(String photoId) async {
    final db = await _db;
    await db.delete('material_photos', where: 'id = ?', whereArgs: [photoId]);
  }

  // ---------------- CERTIFICATES ----------------
  Future<List<MaterialCertificate>> getCertificatesForProject(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'material_certificates',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'created_at DESC',
    );
    return rows.map(MaterialCertificate.fromMap).toList();
  }

  Future<void> saveCertificate(MaterialCertificate cert) async {
    final db = await _db;
    await db.insert('material_certificates', cert.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await logChange(
      projectId: cert.projectId,
      entityType: 'Certificate',
      entityId: cert.id,
      action: 'SAVE',
      summary: 'MTC ${cert.certificateNumber} (Heat: ${cert.heatNumber})',
      performedBy: 'Inspector',
    );
  }

  Future<void> deleteCertificate(String certId) async {
    final db = await _db;
    await db.delete('material_certificates', where: 'id = ?', whereArgs: [certId]);
  }

  Future<void> saveCertificateVerification({
    required String projectId,
    required String materialId,
    required String certificateId,
    required List<CertificateVerificationRow> rows,
    required String overallResult,
    required String verifiedBy,
  }) async {
    final db = await _db;
    await db.insert(
      'certificate_verifications',
      {
        'id': '${materialId}_$certificateId',
        'project_id': projectId,
        'material_id': materialId,
        'certificate_id': certificateId,
        'rows_json': jsonEncode(rows.map((e) => e.toMap()).toList()),
        'overall_result': overallResult,
        'verified_by': verifiedBy,
        'verified_at': IdGenerator.nowIso(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------- NDT PENETRANT TEST ----------------
  Future<List<NdtInspection>> getNdtInspectionsForProject(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'ndt_inspections',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'updated_at DESC',
    );
    return rows.map(NdtInspection.fromMap).toList();
  }

  Future<List<NdtInspection>> getAllNdtInspections() async {
    final db = await _db;
    final rows = await db.query('ndt_inspections', orderBy: 'updated_at DESC');
    return rows.map(NdtInspection.fromMap).toList();
  }

  Future<void> saveNdtInspection(NdtInspection ndt) async {
    final db = await _db;
    await db.insert('ndt_inspections', ndt.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await logChange(
      projectId: ndt.projectId,
      entityType: 'NDT',
      entityId: ndt.id,
      action: 'SAVE',
      summary: 'NDT PT ${ndt.vesselNumber} - ${ndt.equipmentName}',
      performedBy: ndt.inspectorName,
    );
  }

  Future<void> deleteNdtInspection(String ndtId) async {
    final db = await _db;
    await db.delete('ndt_inspections', where: 'id = ?', whereArgs: [ndtId]);
  }

  Future<List<NdtJoint>> getJointsForNdt(String ndtInspectionId) async {
    final db = await _db;
    final rows = await db.query(
      'ndt_joints',
      where: 'ndt_inspection_id = ?',
      whereArgs: [ndtInspectionId],
      orderBy: 'item_no ASC',
    );
    return rows.map(NdtJoint.fromMap).toList();
  }

  Future<List<NdtJoint>> getJointsForProject(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'ndt_joints',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'item_no ASC',
    );
    return rows.map(NdtJoint.fromMap).toList();
  }

  Future<List<NdtJoint>> getAllJoints() async {
    final db = await _db;
    final rows = await db.query('ndt_joints', orderBy: 'updated_at DESC');
    return rows.map(NdtJoint.fromMap).toList();
  }

  Future<String> nextJointCode(String projectId) async {
    final db = await _db;
    final count = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM ndt_joints WHERE project_id = ?',
            [projectId])) ??
        0;
    return IdGenerator.formatJointCode(count + 1);
  }

  Future<void> saveJoint(NdtJoint joint) async {
    final db = await _db;
    await db.insert('ndt_joints', joint.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteJoint(String jointId) async {
    final db = await _db;
    await db.delete('ndt_joints', where: 'id = ?', whereArgs: [jointId]);
  }

  Future<List<JointPhoto>> getJointPhotos(String jointId) async {
    final db = await _db;
    final rows = await db.query(
      'joint_photos',
      where: 'joint_id = ?',
      whereArgs: [jointId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(JointPhoto.fromMap).toList();
  }

  Future<List<JointPhoto>> getProjectJointPhotos(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'joint_photos',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'timestamp DESC',
    );
    return rows.map(JointPhoto.fromMap).toList();
  }

  Future<void> saveJointPhoto(JointPhoto photo) async {
    final db = await _db;
    await db.insert('joint_photos', photo.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteJointPhoto(String photoId) async {
    final db = await _db;
    await db.delete('joint_photos', where: 'id = ?', whereArgs: [photoId]);
  }

  // ---------------- REPORTS ----------------
  Future<List<InspectionReportRecord>> getReportsForProject(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'inspection_reports',
      where: 'project_id = ?',
      whereArgs: [projectId],
      orderBy: 'created_at DESC',
    );
    return rows.map(InspectionReportRecord.fromMap).toList();
  }

  Future<void> saveReportRecord(InspectionReportRecord record) async {
    final db = await _db;
    await db.insert('inspection_reports', record.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await logChange(
      projectId: record.projectId,
      entityType: 'Report',
      entityId: record.id,
      action: 'EXPORT',
      summary: 'Exported ${record.format} report ${record.reportNumber}',
      performedBy: 'Inspector',
    );
  }

  // ---------------- CUSTOM CHECKLIST ----------------
  Future<List<String>> getCustomChecklist(String projectId) async {
    final db = await _db;
    final rows = await db.query(
      'custom_checklists',
      where: 'project_id = ?',
      whereArgs: [projectId],
    );
    if (rows.isEmpty) {
      return List<String>.from(AppConstants.defaultPhysicalChecklistItems);
    }
    final decoded = jsonDecode(rows.first['items_json'] as String) as List<dynamic>;
    return decoded.map((e) => e.toString()).toList();
  }

  Future<void> saveCustomChecklist(String projectId, List<String> items) async {
    final db = await _db;
    await db.insert(
      'custom_checklists',
      {
        'id': projectId,
        'project_id': projectId,
        'items_json': jsonEncode(items),
        'updated_at': IdGenerator.nowIso(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---------------- PROFILE & AUDIT ----------------
  Future<InspectorProfile> getInspectorProfile() async {
    final db = await _db;
    final rows = await db.query('inspector_profiles', limit: 1);
    if (rows.isEmpty) {
      return InspectorProfile(id: 'default_inspector', updatedAt: IdGenerator.nowIso());
    }
    return InspectorProfile.fromMap(rows.first);
  }

  Future<void> saveInspectorProfile(InspectorProfile profile) async {
    final db = await _db;
    await db.insert('inspector_profiles', profile.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> logChange({
    required String projectId,
    required String entityType,
    required String entityId,
    required String action,
    required String summary,
    required String performedBy,
  }) async {
    final db = await _db;
    final entry = ChangeHistoryEntry(
      id: IdGenerator.newUuid(),
      projectId: projectId,
      entityType: entityType,
      entityId: entityId,
      action: action,
      summary: summary,
      performedBy: performedBy,
      timestamp: IdGenerator.nowIso(),
    );
    await db.insert('change_history', entry.toMap());
  }

  Future<List<ChangeHistoryEntry>> getRecentHistory({int limit = 25}) async {
    final db = await _db;
    final rows = await db.query(
      'change_history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return rows.map(ChangeHistoryEntry.fromMap).toList();
  }
}
