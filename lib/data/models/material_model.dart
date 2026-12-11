import 'dart:convert';
import '../../core/constants/app_constants.dart';

class PhysicalChecklistItem {
  final String name;
  final String result; // Accept, Reject, Hold, Not Applicable
  final String remarks;

  const PhysicalChecklistItem({
    required this.name,
    this.result = 'Accept',
    this.remarks = '',
  });

  PhysicalChecklistItem copyWith({
    String? name,
    String? result,
    String? remarks,
  }) =>
      PhysicalChecklistItem(
        name: name ?? this.name,
        result: result ?? this.result,
        remarks: remarks ?? this.remarks,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'result': result,
        'remarks': remarks,
      };

  factory PhysicalChecklistItem.fromMap(Map<String, dynamic> map) =>
      PhysicalChecklistItem(
        name: map['name'] as String? ?? '',
        result: map['result'] as String? ?? 'Accept',
        remarks: map['remarks'] as String? ?? '',
      );
}

class MaterialItem {
  final String id;
  final String projectId;
  final String materialCode; // Auto MAT-001
  final String itemNumber;
  final String materialDescription;
  final String materialType;
  final String materialGrade;
  final String materialSpecification;
  final String sizeDimension;
  final String nominalThickness;
  final double documentQuantity;
  final double actualQuantity;
  final String unit;
  final String heatNumberDoc;
  final String heatNumberActual;
  final String heatVerificationResult; // Match, Not Match, Not Verified
  final String certificateId;
  final String certificateNumber;
  final String drawingNumber;
  final String poNumber;
  final String doNumber;
  final String manufacturer;
  final String countryOfOrigin;
  final String inspectionDate;
  final String inspectionLocation;
  final String inspectorName;
  final String inspectionStatus; // Pending, In Progress, Accept, Hold, Reject
  final String remarks;
  final List<PhysicalChecklistItem> checklist;
  final bool docsConfirmed;
  final bool needsOcrReview;
  final String createdAt;
  final String updatedAt;

  const MaterialItem({
    required this.id,
    required this.projectId,
    required this.materialCode,
    this.itemNumber = '',
    this.materialDescription = '',
    this.materialType = '',
    this.materialGrade = '',
    this.materialSpecification = '',
    this.sizeDimension = '',
    this.nominalThickness = '',
    this.documentQuantity = 0,
    this.actualQuantity = 0,
    this.unit = 'PCS',
    this.heatNumberDoc = '',
    this.heatNumberActual = '',
    this.heatVerificationResult = AppConstants.verifyNotVerified,
    this.certificateId = '',
    this.certificateNumber = '',
    this.drawingNumber = '',
    this.poNumber = '',
    this.doNumber = '',
    this.manufacturer = '',
    this.countryOfOrigin = '',
    this.inspectionDate = '',
    this.inspectionLocation = '',
    this.inspectorName = '',
    this.inspectionStatus = AppConstants.statusPending,
    this.remarks = '',
    this.checklist = const [],
    this.docsConfirmed = false,
    this.needsOcrReview = false,
    required this.createdAt,
    required this.updatedAt,
  });

  double get quantityDifference => actualQuantity - documentQuantity;
  bool get hasQuantityMismatch => (actualQuantity - documentQuantity).abs() > 0.0001;

  MaterialItem copyWith({
    String? id,
    String? projectId,
    String? materialCode,
    String? itemNumber,
    String? materialDescription,
    String? materialType,
    String? materialGrade,
    String? materialSpecification,
    String? sizeDimension,
    String? nominalThickness,
    double? documentQuantity,
    double? actualQuantity,
    String? unit,
    String? heatNumberDoc,
    String? heatNumberActual,
    String? heatVerificationResult,
    String? certificateId,
    String? certificateNumber,
    String? drawingNumber,
    String? poNumber,
    String? doNumber,
    String? manufacturer,
    String? countryOfOrigin,
    String? inspectionDate,
    String? inspectionLocation,
    String? inspectorName,
    String? inspectionStatus,
    String? remarks,
    List<PhysicalChecklistItem>? checklist,
    bool? docsConfirmed,
    bool? needsOcrReview,
    String? createdAt,
    String? updatedAt,
  }) {
    return MaterialItem(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      materialCode: materialCode ?? this.materialCode,
      itemNumber: itemNumber ?? this.itemNumber,
      materialDescription: materialDescription ?? this.materialDescription,
      materialType: materialType ?? this.materialType,
      materialGrade: materialGrade ?? this.materialGrade,
      materialSpecification: materialSpecification ?? this.materialSpecification,
      sizeDimension: sizeDimension ?? this.sizeDimension,
      nominalThickness: nominalThickness ?? this.nominalThickness,
      documentQuantity: documentQuantity ?? this.documentQuantity,
      actualQuantity: actualQuantity ?? this.actualQuantity,
      unit: unit ?? this.unit,
      heatNumberDoc: heatNumberDoc ?? this.heatNumberDoc,
      heatNumberActual: heatNumberActual ?? this.heatNumberActual,
      heatVerificationResult: heatVerificationResult ?? this.heatVerificationResult,
      certificateId: certificateId ?? this.certificateId,
      certificateNumber: certificateNumber ?? this.certificateNumber,
      drawingNumber: drawingNumber ?? this.drawingNumber,
      poNumber: poNumber ?? this.poNumber,
      doNumber: doNumber ?? this.doNumber,
      manufacturer: manufacturer ?? this.manufacturer,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      inspectionDate: inspectionDate ?? this.inspectionDate,
      inspectionLocation: inspectionLocation ?? this.inspectionLocation,
      inspectorName: inspectorName ?? this.inspectorName,
      inspectionStatus: inspectionStatus ?? this.inspectionStatus,
      remarks: remarks ?? this.remarks,
      checklist: checklist ?? this.checklist,
      docsConfirmed: docsConfirmed ?? this.docsConfirmed,
      needsOcrReview: needsOcrReview ?? this.needsOcrReview,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'material_code': materialCode,
        'item_number': itemNumber,
        'material_description': materialDescription,
        'material_type': materialType,
        'material_grade': materialGrade,
        'material_specification': materialSpecification,
        'size_dimension': sizeDimension,
        'nominal_thickness': nominalThickness,
        'document_quantity': documentQuantity,
        'actual_quantity': actualQuantity,
        'unit': unit,
        'heat_number_doc': heatNumberDoc,
        'heat_number_actual': heatNumberActual,
        'heat_verification_result': heatVerificationResult,
        'certificate_id': certificateId,
        'certificate_number': certificateNumber,
        'drawing_number': drawingNumber,
        'po_number': poNumber,
        'do_number': doNumber,
        'manufacturer': manufacturer,
        'country_of_origin': countryOfOrigin,
        'inspection_date': inspectionDate,
        'inspection_location': inspectionLocation,
        'inspector_name': inspectorName,
        'inspection_status': inspectionStatus,
        'remarks': remarks,
        'checklist_json': jsonEncode(checklist.map((e) => e.toMap()).toList()),
        'docs_confirmed': docsConfirmed ? 1 : 0,
        'needs_ocr_review': needsOcrReview ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory MaterialItem.fromMap(Map<String, dynamic> map) {
    final rawList = map['checklist_json'] as String? ?? '[]';
    final List<dynamic> decoded = jsonDecode(rawList) as List<dynamic>;
    return MaterialItem(
      id: map['id'] as String,
      projectId: map['project_id'] as String,
      materialCode: map['material_code'] as String? ?? '',
      itemNumber: map['item_number'] as String? ?? '',
      materialDescription: map['material_description'] as String? ?? '',
      materialType: map['material_type'] as String? ?? '',
      materialGrade: map['material_grade'] as String? ?? '',
      materialSpecification: map['material_specification'] as String? ?? '',
      sizeDimension: map['size_dimension'] as String? ?? '',
      nominalThickness: map['nominal_thickness'] as String? ?? '',
      documentQuantity: (map['document_quantity'] as num? ?? 0).toDouble(),
      actualQuantity: (map['actual_quantity'] as num? ?? 0).toDouble(),
      unit: map['unit'] as String? ?? 'PCS',
      heatNumberDoc: map['heat_number_doc'] as String? ?? '',
      heatNumberActual: map['heat_number_actual'] as String? ?? '',
      heatVerificationResult:
          map['heat_verification_result'] as String? ?? AppConstants.verifyNotVerified,
      certificateId: map['certificate_id'] as String? ?? '',
      certificateNumber: map['certificate_number'] as String? ?? '',
      drawingNumber: map['drawing_number'] as String? ?? '',
      poNumber: map['po_number'] as String? ?? '',
      doNumber: map['do_number'] as String? ?? '',
      manufacturer: map['manufacturer'] as String? ?? '',
      countryOfOrigin: map['country_of_origin'] as String? ?? '',
      inspectionDate: map['inspection_date'] as String? ?? '',
      inspectionLocation: map['inspection_location'] as String? ?? '',
      inspectorName: map['inspector_name'] as String? ?? '',
      inspectionStatus:
          map['inspection_status'] as String? ?? AppConstants.statusPending,
      remarks: map['remarks'] as String? ?? '',
      checklist: decoded
          .map((e) => PhysicalChecklistItem.fromMap(e as Map<String, dynamic>))
          .toList(),
      docsConfirmed: (map['docs_confirmed'] as int? ?? 0) == 1,
      needsOcrReview: (map['needs_ocr_review'] as int? ?? 0) == 1,
      createdAt: map['created_at'] as String? ?? '',
      updatedAt: map['updated_at'] as String? ?? '',
    );
  }
}

class MaterialPhoto {
  final String id;
  final String projectId;
  final String materialId;
  final String category; // Quantity, Physical, Heat Number, Certificate, Additional
  final String filePath;
  final String fileName;
  final String caption;
  final String remarks;
  final String timestamp;
  final bool needsReview;

  const MaterialPhoto({
    required this.id,
    required this.projectId,
    required this.materialId,
    required this.category,
    required this.filePath,
    required this.fileName,
    this.caption = '',
    this.remarks = '',
    required this.timestamp,
    this.needsReview = false,
  });

  MaterialPhoto copyWith({
    String? filePath,
    String? fileName,
    String? caption,
    String? remarks,
    String? timestamp,
    bool? needsReview,
  }) =>
      MaterialPhoto(
        id: id,
        projectId: projectId,
        materialId: materialId,
        category: category,
        filePath: filePath ?? this.filePath,
        fileName: fileName ?? this.fileName,
        caption: caption ?? this.caption,
        remarks: remarks ?? this.remarks,
        timestamp: timestamp ?? this.timestamp,
        needsReview: needsReview ?? this.needsReview,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'material_id': materialId,
        'category': category,
        'file_path': filePath,
        'file_name': fileName,
        'caption': caption,
        'remarks': remarks,
        'timestamp': timestamp,
        'needs_review': needsReview ? 1 : 0,
      };

  factory MaterialPhoto.fromMap(Map<String, dynamic> map) => MaterialPhoto(
        id: map['id'] as String,
        projectId: map['project_id'] as String,
        materialId: map['material_id'] as String,
        category: map['category'] as String,
        filePath: map['file_path'] as String,
        fileName: map['file_name'] as String? ?? '',
        caption: map['caption'] as String? ?? '',
        remarks: map['remarks'] as String? ?? '',
        timestamp: map['timestamp'] as String? ?? '',
        needsReview: (map['needs_review'] as int? ?? 0) == 1,
      );
}
