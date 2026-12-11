import '../../core/constants/app_constants.dart';

class NdtInspection {
  final String id;
  final String projectId;
  final String equipmentName;
  final String equipmentNumber;
  final String vesselNumber;
  final String inspectionDate;
  final String inspectionLocation;
  final String materialSpecification;
  final String weldingProcess;
  final String inspectionStandard;
  final String inspectionProcedure;
  final String penetrantType;
  final String developerType;
  final String cleanerType;
  final String penetrantBatchNumber;
  final String developerBatchNumber;
  final String cleanerBatchNumber;
  final String inspectorName;
  final String inspectorQualification;
  final String ambientTemperature;
  final String surfaceTemperature;
  final String dwellTime;
  final String developmentTime;
  final String createdAt;
  final String updatedAt;

  const NdtInspection({
    required this.id,
    required this.projectId,
    this.equipmentName = '',
    this.equipmentNumber = '',
    this.vesselNumber = '',
    this.inspectionDate = '',
    this.inspectionLocation = '',
    this.materialSpecification = '',
    this.weldingProcess = '',
    this.inspectionStandard = 'ASME Sec. V Art. 6 / Sec. VIII Div. 1',
    this.inspectionProcedure = '',
    this.penetrantType = 'Visible Solvent Removable (Type II)',
    this.developerType = 'Non-Aqueous Wet (Form d)',
    this.cleanerType = 'Solvent Cleaner (Class 2)',
    this.penetrantBatchNumber = '',
    this.developerBatchNumber = '',
    this.cleanerBatchNumber = '',
    this.inspectorName = '',
    this.inspectorQualification = 'ASNT Level II PT',
    this.ambientTemperature = '28 °C',
    this.surfaceTemperature = '30 °C',
    this.dwellTime = '15 min',
    this.developmentTime = '10 min',
    required this.createdAt,
    required this.updatedAt,
  });

  NdtInspection copyWith({
    String? equipmentName,
    String? equipmentNumber,
    String? vesselNumber,
    String? inspectionDate,
    String? inspectionLocation,
    String? materialSpecification,
    String? weldingProcess,
    String? inspectionStandard,
    String? inspectionProcedure,
    String? penetrantType,
    String? developerType,
    String? cleanerType,
    String? penetrantBatchNumber,
    String? developerBatchNumber,
    String? cleanerBatchNumber,
    String? inspectorName,
    String? inspectorQualification,
    String? ambientTemperature,
    String? surfaceTemperature,
    String? dwellTime,
    String? developmentTime,
    String? updatedAt,
  }) =>
      NdtInspection(
        id: id,
        projectId: projectId,
        equipmentName: equipmentName ?? this.equipmentName,
        equipmentNumber: equipmentNumber ?? this.equipmentNumber,
        vesselNumber: vesselNumber ?? this.vesselNumber,
        inspectionDate: inspectionDate ?? this.inspectionDate,
        inspectionLocation: inspectionLocation ?? this.inspectionLocation,
        materialSpecification: materialSpecification ?? this.materialSpecification,
        weldingProcess: weldingProcess ?? this.weldingProcess,
        inspectionStandard: inspectionStandard ?? this.inspectionStandard,
        inspectionProcedure: inspectionProcedure ?? this.inspectionProcedure,
        penetrantType: penetrantType ?? this.penetrantType,
        developerType: developerType ?? this.developerType,
        cleanerType: cleanerType ?? this.cleanerType,
        penetrantBatchNumber: penetrantBatchNumber ?? this.penetrantBatchNumber,
        developerBatchNumber: developerBatchNumber ?? this.developerBatchNumber,
        cleanerBatchNumber: cleanerBatchNumber ?? this.cleanerBatchNumber,
        inspectorName: inspectorName ?? this.inspectorName,
        inspectorQualification: inspectorQualification ?? this.inspectorQualification,
        ambientTemperature: ambientTemperature ?? this.ambientTemperature,
        surfaceTemperature: surfaceTemperature ?? this.surfaceTemperature,
        dwellTime: dwellTime ?? this.dwellTime,
        developmentTime: developmentTime ?? this.developmentTime,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'equipment_name': equipmentName,
        'equipment_number': equipmentNumber,
        'vessel_number': vesselNumber,
        'inspection_date': inspectionDate,
        'inspection_location': inspectionLocation,
        'material_specification': materialSpecification,
        'welding_process': weldingProcess,
        'inspection_standard': inspectionStandard,
        'inspection_procedure': inspectionProcedure,
        'penetrant_type': penetrantType,
        'developer_type': developerType,
        'cleaner_type': cleanerType,
        'penetrant_batch_number': penetrantBatchNumber,
        'developer_batch_number': developerBatchNumber,
        'cleaner_batch_number': cleanerBatchNumber,
        'inspector_name': inspectorName,
        'inspector_qualification': inspectorQualification,
        'ambient_temperature': ambientTemperature,
        'surface_temperature': surfaceTemperature,
        'dwell_time': dwellTime,
        'development_time': developmentTime,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory NdtInspection.fromMap(Map<String, dynamic> map) => NdtInspection(
        id: map['id'] as String,
        projectId: map['project_id'] as String,
        equipmentName: map['equipment_name'] as String? ?? '',
        equipmentNumber: map['equipment_number'] as String? ?? '',
        vesselNumber: map['vessel_number'] as String? ?? '',
        inspectionDate: map['inspection_date'] as String? ?? '',
        inspectionLocation: map['inspection_location'] as String? ?? '',
        materialSpecification: map['material_specification'] as String? ?? '',
        weldingProcess: map['welding_process'] as String? ?? '',
        inspectionStandard: map['inspection_standard'] as String? ?? '',
        inspectionProcedure: map['inspection_procedure'] as String? ?? '',
        penetrantType: map['penetrant_type'] as String? ?? '',
        developerType: map['developer_type'] as String? ?? '',
        cleanerType: map['cleaner_type'] as String? ?? '',
        penetrantBatchNumber: map['penetrant_batch_number'] as String? ?? '',
        developerBatchNumber: map['developer_batch_number'] as String? ?? '',
        cleanerBatchNumber: map['cleaner_batch_number'] as String? ?? '',
        inspectorName: map['inspector_name'] as String? ?? '',
        inspectorQualification: map['inspector_qualification'] as String? ?? '',
        ambientTemperature: map['ambient_temperature'] as String? ?? '',
        surfaceTemperature: map['surface_temperature'] as String? ?? '',
        dwellTime: map['dwell_time'] as String? ?? '',
        developmentTime: map['development_time'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );
}

class NdtJoint {
  final String id;
  final String projectId;
  final String ndtInspectionId;
  final String jointCode; // Auto JNT-001
  final int itemNo;
  final String jointNumber;
  final String vesselNumber;
  final String jointLocation;
  final String weldType;
  final String weldSize;
  final String materialSpecification;
  final String inspectionDate;
  final String typeOfIndication;
  final String locationOfIndication;
  final String sizeOfIndication;
  final String indicationRelevance; // Relevant, Non-Relevant, None
  final String evaluationResult; // Accept, Reject, Repair Required, Re-inspection Required, Hold
  final String acceptanceCriteria;
  final String inspectionStatus;
  final String remarks;
  final String createdAt;
  final String updatedAt;

  const NdtJoint({
    required this.id,
    required this.projectId,
    required this.ndtInspectionId,
    required this.jointCode,
    this.itemNo = 1,
    this.jointNumber = '',
    this.vesselNumber = '',
    this.jointLocation = '',
    this.weldType = 'Butt Weld',
    this.weldSize = '',
    this.materialSpecification = '',
    this.inspectionDate = '',
    this.typeOfIndication = 'None',
    this.locationOfIndication = '-',
    this.sizeOfIndication = '-',
    this.indicationRelevance = 'None',
    this.evaluationResult = AppConstants.statusPending,
    this.acceptanceCriteria = 'ASME Sec. VIII Div. 1 App. 8',
    this.inspectionStatus = AppConstants.statusPending,
    this.remarks = '',
    required this.createdAt,
    required this.updatedAt,
  });

  NdtJoint copyWith({
    int? itemNo,
    String? jointNumber,
    String? vesselNumber,
    String? jointLocation,
    String? weldType,
    String? weldSize,
    String? materialSpecification,
    String? inspectionDate,
    String? typeOfIndication,
    String? locationOfIndication,
    String? sizeOfIndication,
    String? indicationRelevance,
    String? evaluationResult,
    String? acceptanceCriteria,
    String? inspectionStatus,
    String? remarks,
    String? updatedAt,
  }) =>
      NdtJoint(
        id: id,
        projectId: projectId,
        ndtInspectionId: ndtInspectionId,
        jointCode: jointCode,
        itemNo: itemNo ?? this.itemNo,
        jointNumber: jointNumber ?? this.jointNumber,
        vesselNumber: vesselNumber ?? this.vesselNumber,
        jointLocation: jointLocation ?? this.jointLocation,
        weldType: weldType ?? this.weldType,
        weldSize: weldSize ?? this.weldSize,
        materialSpecification: materialSpecification ?? this.materialSpecification,
        inspectionDate: inspectionDate ?? this.inspectionDate,
        typeOfIndication: typeOfIndication ?? this.typeOfIndication,
        locationOfIndication: locationOfIndication ?? this.locationOfIndication,
        sizeOfIndication: sizeOfIndication ?? this.sizeOfIndication,
        indicationRelevance: indicationRelevance ?? this.indicationRelevance,
        evaluationResult: evaluationResult ?? this.evaluationResult,
        acceptanceCriteria: acceptanceCriteria ?? this.acceptanceCriteria,
        inspectionStatus: inspectionStatus ?? this.inspectionStatus,
        remarks: remarks ?? this.remarks,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'ndt_inspection_id': ndtInspectionId,
        'joint_code': jointCode,
        'item_no': itemNo,
        'joint_number': jointNumber,
        'vessel_number': vesselNumber,
        'joint_location': jointLocation,
        'weld_type': weldType,
        'weld_size': weldSize,
        'material_specification': materialSpecification,
        'inspection_date': inspectionDate,
        'type_of_indication': typeOfIndication,
        'location_of_indication': locationOfIndication,
        'size_of_indication': sizeOfIndication,
        'indication_relevance': indicationRelevance,
        'evaluation_result': evaluationResult,
        'acceptance_criteria': acceptanceCriteria,
        'inspection_status': inspectionStatus,
        'remarks': remarks,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory NdtJoint.fromMap(Map<String, dynamic> map) => NdtJoint(
        id: map['id'] as String,
        projectId: map['project_id'] as String,
        ndtInspectionId: map['ndt_inspection_id'] as String,
        jointCode: map['joint_code'] as String? ?? '',
        itemNo: map['item_no'] as int? ?? 1,
        jointNumber: map['joint_number'] as String? ?? '',
        vesselNumber: map['vessel_number'] as String? ?? '',
        jointLocation: map['joint_location'] as String? ?? '',
        weldType: map['weld_type'] as String? ?? '',
        weldSize: map['weld_size'] as String? ?? '',
        materialSpecification: map['material_specification'] as String? ?? '',
        inspectionDate: map['inspection_date'] as String? ?? '',
        typeOfIndication: map['type_of_indication'] as String? ?? 'None',
        locationOfIndication: map['location_of_indication'] as String? ?? '-',
        sizeOfIndication: map['size_of_indication'] as String? ?? '-',
        indicationRelevance: map['indication_relevance'] as String? ?? 'None',
        evaluationResult:
            map['evaluation_result'] as String? ?? AppConstants.statusPending,
        acceptanceCriteria: map['acceptance_criteria'] as String? ?? '',
        inspectionStatus:
            map['inspection_status'] as String? ?? AppConstants.statusPending,
        remarks: map['remarks'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );
}

class JointPhoto {
  final String id;
  final String projectId;
  final String jointId;
  final String category; // Before, After
  final String filePath;
  final String fileName;
  final String caption;
  final String remarks;
  final String timestamp;

  const JointPhoto({
    required this.id,
    required this.projectId,
    required this.jointId,
    required this.category,
    required this.filePath,
    required this.fileName,
    this.caption = '',
    this.remarks = '',
    required this.timestamp,
  });

  JointPhoto copyWith({
    String? filePath,
    String? fileName,
    String? caption,
    String? remarks,
    String? timestamp,
  }) =>
      JointPhoto(
        id: id,
        projectId: projectId,
        jointId: jointId,
        category: category,
        filePath: filePath ?? this.filePath,
        fileName: fileName ?? this.fileName,
        caption: caption ?? this.caption,
        remarks: remarks ?? this.remarks,
        timestamp: timestamp ?? this.timestamp,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'joint_id': jointId,
        'category': category,
        'file_path': filePath,
        'file_name': fileName,
        'caption': caption,
        'remarks': remarks,
        'timestamp': timestamp,
      };

  factory JointPhoto.fromMap(Map<String, dynamic> map) => JointPhoto(
        id: map['id'] as String,
        projectId: map['project_id'] as String,
        jointId: map['joint_id'] as String,
        category: map['category'] as String,
        filePath: map['file_path'] as String,
        fileName: map['file_name'] as String? ?? '',
        caption: map['caption'] as String? ?? '',
        remarks: map['remarks'] as String? ?? '',
        timestamp: map['timestamp'] as String? ?? '',
      );
}
