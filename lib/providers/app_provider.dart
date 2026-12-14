import 'dart:io';
import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/id_generator.dart';
import '../data/models/audit_models.dart';
import '../data/models/certificate_model.dart';
import '../data/models/material_model.dart';
import '../data/models/ndt_model.dart';
import '../data/models/project_model.dart';
import '../data/models/report_config_model.dart';
import '../data/repositories/q_inspect_repository.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  final QInspectRepository _repo = QInspectRepository();

  bool isLoading = false;
  int selectedNavIndex = 0;

  List<ProjectModel> projects = [];
  ProjectModel? activeProject;

  // Global KPI stats
  List<MaterialItem> allMaterials = [];
  List<NdtInspection> allNdtInspections = [];
  List<NdtJoint> allJoints = [];
  List<ChangeHistoryEntry> recentHistory = [];
  InspectorProfile? inspectorProfile;

  // Active project scoped data
  List<MaterialItem> projectMaterials = [];
  Map<String, List<MaterialPhoto>> materialPhotosMap = {};
  List<MaterialCertificate> projectCertificates = [];
  List<NdtInspection> projectNdtInspections = [];
  Map<String, List<NdtJoint>> ndtJointsMap = {};
  Map<String, List<JointPhoto>> jointPhotosMap = {};
  List<InspectionReportRecord> projectReports = [];
  List<String> projectChecklistTemplate =
      List<String>.from(AppConstants.defaultPhysicalChecklistItems);

  // Dashboard KPIs
  int get totalProjects => projects.where((p) => !p.isArchived).length;
  int get totalMaterials => allMaterials.length;
  int get totalMaterialsInspected => allMaterials
      .where((m) => m.inspectionStatus != AppConstants.statusPending)
      .length;
  int get totalNdtInspections => allNdtInspections.length;
  int get totalJoints => allJoints.length;

  int get pendingInspections =>
      allMaterials.where((m) => m.inspectionStatus == AppConstants.statusPending).length +
      allJoints.where((j) => j.inspectionStatus == AppConstants.statusPending).length;

  int get completedInspections =>
      allMaterials.where((m) => m.inspectionStatus == AppConstants.statusAccept).length +
      allJoints.where((j) => j.inspectionStatus == AppConstants.statusAccept).length;

  int get holdInspections =>
      allMaterials.where((m) => m.inspectionStatus == AppConstants.statusHold).length +
      allJoints.where((j) => j.inspectionStatus == AppConstants.statusHold).length;

  int get rejectedInspections =>
      allMaterials.where((m) => m.inspectionStatus == AppConstants.statusReject).length +
      allJoints.where((j) => j.inspectionStatus == AppConstants.statusReject).length;

  void setNavIndex(int index) {
    selectedNavIndex = index;
    notifyListeners();
  }

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    try {
      await refreshGlobalData();
      if (projects.isNotEmpty && activeProject == null) {
        await selectProject(projects.first);
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshGlobalData() async {
    projects = await _repo.getProjects();
    allMaterials = await _repo.getAllMaterials();
    allNdtInspections = await _repo.getAllNdtInspections();
    allJoints = await _repo.getAllJoints();
    recentHistory = await _repo.getRecentHistory();
    inspectorProfile = await _repo.getInspectorProfile();
    notifyListeners();
  }

  Future<void> selectProject(ProjectModel project) async {
    activeProject = project;
    await refreshActiveProjectData();
  }

  Future<void> refreshActiveProjectData() async {
    final proj = activeProject;
    if (proj == null) return;

    projectMaterials = await _repo.getMaterialsForProject(proj.id);
    final matPhotos = await _repo.getProjectMaterialPhotos(proj.id);
    materialPhotosMap = {};
    for (final ph in matPhotos) {
      materialPhotosMap.putIfAbsent(ph.materialId, () => []).add(ph);
    }

    projectCertificates = await _repo.getCertificatesForProject(proj.id);
    projectNdtInspections = await _repo.getNdtInspectionsForProject(proj.id);
    ndtJointsMap = {};
    for (final ndt in projectNdtInspections) {
      ndtJointsMap[ndt.id] = await _repo.getJointsForNdt(ndt.id);
    }

    final jPhotos = await _repo.getProjectJointPhotos(proj.id);
    jointPhotosMap = {};
    for (final ph in jPhotos) {
      jointPhotosMap.putIfAbsent(ph.jointId, () => []).add(ph);
    }

    projectReports = await _repo.getReportsForProject(proj.id);
    projectChecklistTemplate = await _repo.getCustomChecklist(proj.id);
    await refreshGlobalData();
  }

  // ---------------- PROJECT ACTIONS ----------------
  Future<void> saveProject(ProjectModel project) async {
    await _repo.saveProject(project,
        actor: inspectorProfile?.name ?? 'Inspector');
    activeProject = project;
    await refreshActiveProjectData();
  }

  Future<void> deleteProject(String projectId) async {
    await _repo.deleteProject(projectId);
    if (activeProject?.id == projectId) {
      activeProject = null;
      projectMaterials = [];
      projectCertificates = [];
      projectNdtInspections = [];
    }
    await refreshGlobalData();
    if (activeProject == null && projects.isNotEmpty) {
      await selectProject(projects.first);
    }
  }

  Future<void> duplicateProject(ProjectModel source) async {
    final copy = await _repo.duplicateProject(source);
    await selectProject(copy);
  }

  // ---------------- MATERIAL ACTIONS ----------------
  Future<MaterialItem> createMaterial({
    String itemNumber = '',
    String description = '',
    String type = '',
    String grade = '',
    String spec = '',
    String size = '',
    double docQty = 0,
    String unit = 'PCS',
    String heatDoc = '',
    String certNo = '',
    String drawingNo = '',
    String poNo = '',
    String remarks = '',
    bool needsOcrReview = false,
  }) async {
    final proj = activeProject!;
    final code = await _repo.nextMaterialCode(proj.id);
    final now = IdGenerator.nowIso();
    final checklist = projectChecklistTemplate
        .map((name) => PhysicalChecklistItem(name: name, result: 'Accept'))
        .toList();

    final item = MaterialItem(
      id: IdGenerator.newUuid(),
      projectId: proj.id,
      materialCode: code,
      itemNumber: itemNumber.isEmpty ? '${projectMaterials.length + 1}' : itemNumber,
      materialDescription: description,
      materialType: type,
      materialGrade: grade,
      materialSpecification: spec,
      sizeDimension: size,
      documentQuantity: docQty,
      actualQuantity: docQty,
      unit: unit,
      heatNumberDoc: heatDoc,
      heatNumberActual: heatDoc,
      certificateNumber: certNo,
      drawingNumber: drawingNo,
      poNumber: poNo,
      inspectionDate: now.substring(0, 10),
      inspectorName: inspectorProfile?.name ?? '',
      checklist: checklist,
      needsOcrReview: needsOcrReview,
      remarks: remarks,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveMaterial(item);
    await refreshActiveProjectData();
    return item;
  }

  Future<void> saveMaterial(MaterialItem item) async {
    await _repo.saveMaterial(item.copyWith(updatedAt: IdGenerator.nowIso()),
        actor: inspectorProfile?.name ?? 'Inspector');
    await refreshActiveProjectData();
  }

  Future<MaterialItem> duplicateMaterial(MaterialItem source) async {
    final code = await _repo.nextMaterialCode(source.projectId);
    final now = IdGenerator.nowIso();
    final copy = source.copyWith(
      id: IdGenerator.newUuid(),
      materialCode: code,
      inspectionStatus: AppConstants.statusPending,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveMaterial(copy);
    await refreshActiveProjectData();
    return copy;
  }

  Future<void> deleteMaterial(String materialId) async {
    if (activeProject == null) return;
    await _repo.deleteMaterial(materialId, activeProject!.id);
    await refreshActiveProjectData();
  }

  Future<void> addMaterialPhoto({
    required MaterialItem material,
    required String category,
    required String sourcePath,
    String caption = '',
    String remarks = '',
  }) async {
    final proj = activeProject!;
    final savedPath = await StorageService.instance.saveMaterialPhotoFile(
      sourcePath: sourcePath,
      projectNumber: proj.projectNumber,
      projectName: proj.projectName,
      materialCode: material.materialCode,
      category: category,
    );
    final photo = MaterialPhoto(
      id: IdGenerator.newUuid(),
      projectId: proj.id,
      materialId: material.id,
      category: category,
      filePath: savedPath,
      fileName: savedPath.split(Platform.pathSeparator).last,
      caption: caption,
      remarks: remarks,
      timestamp: IdGenerator.nowIso(),
    );
    await _repo.saveMaterialPhoto(photo);
    await refreshActiveProjectData();
  }

  Future<void> deleteMaterialPhoto(MaterialPhoto photo) async {
    final f = File(photo.filePath);
    if (await f.exists()) {
      await f.delete();
    }
    await _repo.deleteMaterialPhoto(photo.id);
    await refreshActiveProjectData();
  }

  String categoryPhotoStatus(String materialId, String category) {
    final photos = (materialPhotosMap[materialId] ?? [])
        .where((p) => p.category == category)
        .toList();
    if (photos.isEmpty) return 'Missing';
    if (photos.any((p) => p.needsReview)) return 'Needs Review';
    return 'Complete';
  }

  // ---------------- CERTIFICATE ACTIONS ----------------
  Future<void> saveCertificate(MaterialCertificate cert) async {
    await _repo.saveCertificate(cert);
    await refreshActiveProjectData();
  }

  Future<void> linkCertificateToMaterials(
      MaterialCertificate cert, List<String> materialIds) async {
    for (final m in projectMaterials) {
      if (materialIds.contains(m.id)) {
        await _repo.saveMaterial(m.copyWith(
          certificateId: cert.id,
          certificateNumber: cert.certificateNumber,
          updatedAt: IdGenerator.nowIso(),
        ));
      }
    }
    await refreshActiveProjectData();
  }

  // ---------------- NDT ACTIONS ----------------
  Future<NdtInspection> createNdtInspection({
    required String equipmentName,
    required String vesselNumber,
  }) async {
    final proj = activeProject!;
    final now = IdGenerator.nowIso();
    final ndt = NdtInspection(
      id: IdGenerator.newUuid(),
      projectId: proj.id,
      equipmentName: equipmentName,
      vesselNumber: vesselNumber,
      inspectionDate: now.substring(0, 10),
      inspectorName: inspectorProfile?.name ?? '',
      inspectorQualification: inspectorProfile?.qualification ?? 'ASNT Level II PT',
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveNdtInspection(ndt);
    await refreshActiveProjectData();
    return ndt;
  }

  Future<void> saveNdtInspection(NdtInspection ndt) async {
    await _repo.saveNdtInspection(ndt.copyWith(updatedAt: IdGenerator.nowIso()));
    await refreshActiveProjectData();
  }

  Future<NdtJoint> createJoint(NdtInspection ndt, {String jointNumber = ''}) async {
    final proj = activeProject!;
    final existing = ndtJointsMap[ndt.id] ?? [];
    final code = await _repo.nextJointCode(proj.id);
    final now = IdGenerator.nowIso();
    final joint = NdtJoint(
      id: IdGenerator.newUuid(),
      projectId: proj.id,
      ndtInspectionId: ndt.id,
      jointCode: code,
      itemNo: existing.length + 1,
      jointNumber: jointNumber.isEmpty ? 'W-${existing.length + 1}' : jointNumber,
      vesselNumber: ndt.vesselNumber,
      materialSpecification: ndt.materialSpecification,
      inspectionDate: ndt.inspectionDate,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveJoint(joint);
    await refreshActiveProjectData();
    return joint;
  }

  Future<void> saveJoint(NdtJoint joint) async {
    await _repo.saveJoint(joint.copyWith(updatedAt: IdGenerator.nowIso()));
    await refreshActiveProjectData();
  }

  Future<NdtJoint> duplicateJoint(NdtJoint source, {String? newJointNumber}) async {
    final existing = ndtJointsMap[source.ndtInspectionId] ?? [];
    final code = await _repo.nextJointCode(source.projectId);
    final now = IdGenerator.nowIso();
    final copy = NdtJoint(
      id: IdGenerator.newUuid(),
      projectId: source.projectId,
      ndtInspectionId: source.ndtInspectionId,
      jointCode: code,
      itemNo: existing.length + 1,
      jointNumber: (newJointNumber != null && newJointNumber.trim().isNotEmpty)
          ? newJointNumber.trim()
          : '${source.jointNumber} (Copy)',
      vesselNumber: source.vesselNumber,
      jointLocation: source.jointLocation,
      weldType: source.weldType,
      weldSize: source.weldSize,
      materialSpecification: source.materialSpecification,
      inspectionDate: source.inspectionDate,
      typeOfIndication: source.typeOfIndication,
      locationOfIndication: source.locationOfIndication,
      sizeOfIndication: source.sizeOfIndication,
      indicationRelevance: source.indicationRelevance,
      evaluationResult: source.evaluationResult,
      acceptanceCriteria: source.acceptanceCriteria,
      inspectionStatus: source.inspectionStatus,
      remarks: source.remarks,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveJoint(copy);
    await refreshActiveProjectData();
    return copy;
  }

  Future<void> deleteJoint(String jointId) async {
    await _repo.deleteJoint(jointId);
    await refreshActiveProjectData();
  }

  Future<void> addJointPhoto({
    required NdtJoint joint,
    required String category, // Before or After
    required String sourcePath,
    String caption = '',
    String remarks = '',
  }) async {
    final proj = activeProject!;
    final savedPath = await StorageService.instance.saveJointPhotoFile(
      sourcePath: sourcePath,
      projectNumber: proj.projectNumber,
      projectName: proj.projectName,
      vesselNumber: joint.vesselNumber,
      jointCode: joint.jointCode,
      category: category,
    );
    final photo = JointPhoto(
      id: IdGenerator.newUuid(),
      projectId: proj.id,
      jointId: joint.id,
      category: category,
      filePath: savedPath,
      fileName: savedPath.split(Platform.pathSeparator).last,
      caption: caption,
      remarks: remarks,
      timestamp: IdGenerator.nowIso(),
    );
    await _repo.saveJointPhoto(photo);
    await refreshActiveProjectData();
  }

  Future<void> deleteJointPhoto(JointPhoto photo) async {
    final f = File(photo.filePath);
    if (await f.exists()) {
      await f.delete();
    }
    await _repo.deleteJointPhoto(photo.id);
    await refreshActiveProjectData();
  }

  // ---------------- SETTINGS & REPORTS ----------------
  Future<void> saveInspectorProfile(InspectorProfile profile) async {
    await _repo.saveInspectorProfile(profile);
    inspectorProfile = profile;
    notifyListeners();
  }

  Future<void> saveCustomChecklist(List<String> items) async {
    if (activeProject == null) return;
    await _repo.saveCustomChecklist(activeProject!.id, items);
    projectChecklistTemplate = items;
    notifyListeners();
  }

  Future<void> recordExportedReport(InspectionReportRecord record) async {
    await _repo.saveReportRecord(record);
    await refreshActiveProjectData();
  }
}
