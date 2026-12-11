import '../../core/constants/app_constants.dart';

class MaterialCertificate {
  final String id;
  final String projectId;
  final String certificateNumber;
  final String manufacturer;
  final String heatNumber;
  final String materialDescription;
  final String materialGrade;
  final String materialSpecification;
  final String size;
  final String chemicalComposition;
  final String mechanicalProperties;
  final String tensileStrength;
  final String yieldStrength;
  final String elongation;
  final String hardness;
  final String filePath;
  final String fileName;
  final String documentReference;
  final String createdAt;
  final String updatedAt;

  const MaterialCertificate({
    required this.id,
    required this.projectId,
    required this.certificateNumber,
    this.manufacturer = '',
    this.heatNumber = '',
    this.materialDescription = '',
    this.materialGrade = '',
    this.materialSpecification = '',
    this.size = '',
    this.chemicalComposition = '',
    this.mechanicalProperties = '',
    this.tensileStrength = '',
    this.yieldStrength = '',
    this.elongation = '',
    this.hardness = '',
    this.filePath = '',
    this.fileName = '',
    this.documentReference = '',
    required this.createdAt,
    required this.updatedAt,
  });

  MaterialCertificate copyWith({
    String? certificateNumber,
    String? manufacturer,
    String? heatNumber,
    String? materialDescription,
    String? materialGrade,
    String? materialSpecification,
    String? size,
    String? chemicalComposition,
    String? mechanicalProperties,
    String? tensileStrength,
    String? yieldStrength,
    String? elongation,
    String? hardness,
    String? filePath,
    String? fileName,
    String? documentReference,
    String? updatedAt,
  }) =>
      MaterialCertificate(
        id: id,
        projectId: projectId,
        certificateNumber: certificateNumber ?? this.certificateNumber,
        manufacturer: manufacturer ?? this.manufacturer,
        heatNumber: heatNumber ?? this.heatNumber,
        materialDescription: materialDescription ?? this.materialDescription,
        materialGrade: materialGrade ?? this.materialGrade,
        materialSpecification: materialSpecification ?? this.materialSpecification,
        size: size ?? this.size,
        chemicalComposition: chemicalComposition ?? this.chemicalComposition,
        mechanicalProperties: mechanicalProperties ?? this.mechanicalProperties,
        tensileStrength: tensileStrength ?? this.tensileStrength,
        yieldStrength: yieldStrength ?? this.yieldStrength,
        elongation: elongation ?? this.elongation,
        hardness: hardness ?? this.hardness,
        filePath: filePath ?? this.filePath,
        fileName: fileName ?? this.fileName,
        documentReference: documentReference ?? this.documentReference,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'certificate_number': certificateNumber,
        'manufacturer': manufacturer,
        'heat_number': heatNumber,
        'material_description': materialDescription,
        'material_grade': materialGrade,
        'material_specification': materialSpecification,
        'size': size,
        'chemical_composition': chemicalComposition,
        'mechanical_properties': mechanicalProperties,
        'tensile_strength': tensileStrength,
        'yield_strength': yieldStrength,
        'elongation': elongation,
        'hardness': hardness,
        'file_path': filePath,
        'file_name': fileName,
        'document_reference': documentReference,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory MaterialCertificate.fromMap(Map<String, dynamic> map) =>
      MaterialCertificate(
        id: map['id'] as String,
        projectId: map['project_id'] as String,
        certificateNumber: map['certificate_number'] as String? ?? '',
        manufacturer: map['manufacturer'] as String? ?? '',
        heatNumber: map['heat_number'] as String? ?? '',
        materialDescription: map['material_description'] as String? ?? '',
        materialGrade: map['material_grade'] as String? ?? '',
        materialSpecification: map['material_specification'] as String? ?? '',
        size: map['size'] as String? ?? '',
        chemicalComposition: map['chemical_composition'] as String? ?? '',
        mechanicalProperties: map['mechanical_properties'] as String? ?? '',
        tensileStrength: map['tensile_strength'] as String? ?? '',
        yieldStrength: map['yield_strength'] as String? ?? '',
        elongation: map['elongation'] as String? ?? '',
        hardness: map['hardness'] as String? ?? '',
        filePath: map['file_path'] as String? ?? '',
        fileName: map['file_name'] as String? ?? '',
        documentReference: map['document_reference'] as String? ?? '',
        createdAt: map['created_at'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );
}

class CertificateVerificationRow {
  final String parameter;
  final String materialListValue;
  final String actualMaterialValue;
  final String certificateValue;
  final String result; // MATCH, NOT MATCH, NOT VERIFIED

  const CertificateVerificationRow({
    required this.parameter,
    required this.materialListValue,
    required this.actualMaterialValue,
    required this.certificateValue,
    this.result = AppConstants.verifyNotVerified,
  });

  CertificateVerificationRow copyWith({String? result}) =>
      CertificateVerificationRow(
        parameter: parameter,
        materialListValue: materialListValue,
        actualMaterialValue: actualMaterialValue,
        certificateValue: certificateValue,
        result: result ?? this.result,
      );

  Map<String, dynamic> toMap() => {
        'parameter': parameter,
        'material_list_value': materialListValue,
        'actual_material_value': actualMaterialValue,
        'certificate_value': certificateValue,
        'result': result,
      };

  factory CertificateVerificationRow.fromMap(Map<String, dynamic> map) =>
      CertificateVerificationRow(
        parameter: map['parameter'] as String? ?? '',
        materialListValue: map['material_list_value'] as String? ?? '',
        actualMaterialValue: map['actual_material_value'] as String? ?? '',
        certificateValue: map['certificate_value'] as String? ?? '',
        result: map['result'] as String? ?? AppConstants.verifyNotVerified,
      );
}
