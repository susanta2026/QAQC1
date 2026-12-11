class ProjectModel {
  final String id;
  final String projectName;
  final String projectNumber;
  final String clientOwner;
  final String contractor;
  final String vendorManufacturer;
  final String projectLocation;
  final String projectStartDate;
  final String projectDescription;
  final bool isArchived;
  final String createdAt;
  final String updatedAt;

  const ProjectModel({
    required this.id,
    required this.projectName,
    required this.projectNumber,
    this.clientOwner = '',
    this.contractor = '',
    this.vendorManufacturer = '',
    this.projectLocation = '',
    this.projectStartDate = '',
    this.projectDescription = '',
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
  });

  ProjectModel copyWith({
    String? id,
    String? projectName,
    String? projectNumber,
    String? clientOwner,
    String? contractor,
    String? vendorManufacturer,
    String? projectLocation,
    String? projectStartDate,
    String? projectDescription,
    bool? isArchived,
    String? createdAt,
    String? updatedAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      projectName: projectName ?? this.projectName,
      projectNumber: projectNumber ?? this.projectNumber,
      clientOwner: clientOwner ?? this.clientOwner,
      contractor: contractor ?? this.contractor,
      vendorManufacturer: vendorManufacturer ?? this.vendorManufacturer,
      projectLocation: projectLocation ?? this.projectLocation,
      projectStartDate: projectStartDate ?? this.projectStartDate,
      projectDescription: projectDescription ?? this.projectDescription,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_name': projectName,
        'project_number': projectNumber,
        'client_owner': clientOwner,
        'contractor': contractor,
        'vendor_manufacturer': vendorManufacturer,
        'project_location': projectLocation,
        'project_start_date': projectStartDate,
        'project_description': projectDescription,
        'is_archived': isArchived ? 1 : 0,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory ProjectModel.fromMap(Map<String, dynamic> map) => ProjectModel(
        id: map['id'] as String,
        projectName: map['project_name'] as String? ?? '',
        projectNumber: map['project_number'] as String? ?? '',
        clientOwner: map['client_owner'] as String? ?? '',
        contractor: map['contractor'] as String? ?? '',
        vendorManufacturer: map['vendor_manufacturer'] as String? ?? '',
        projectLocation: map['project_location'] as String? ?? '',
        projectStartDate: map['project_start_date'] as String? ?? '',
        projectDescription: map['project_description'] as String? ?? '',
        isArchived: (map['is_archived'] as int? ?? 0) == 1,
        createdAt: map['created_at'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );
}
