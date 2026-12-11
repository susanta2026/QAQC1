class InspectorProfile {
  final String id;
  final String name;
  final String qualification;
  final String company;
  final String signatureBase64;
  final String updatedAt;

  const InspectorProfile({
    required this.id,
    this.name = 'QA/QC Inspector',
    this.qualification = 'CSWIP 3.1 / ASNT Level II PT',
    this.company = '',
    this.signatureBase64 = '',
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'qualification': qualification,
        'company': company,
        'signature_base64': signatureBase64,
        'updated_at': updatedAt,
      };

  factory InspectorProfile.fromMap(Map<String, dynamic> map) =>
      InspectorProfile(
        id: map['id'] as String,
        name: map['name'] as String? ?? '',
        qualification: map['qualification'] as String? ?? '',
        company: map['company'] as String? ?? '',
        signatureBase64: map['signature_base64'] as String? ?? '',
        updatedAt: map['updated_at'] as String? ?? '',
      );
}

class ChangeHistoryEntry {
  final String id;
  final String projectId;
  final String entityType; // Project, Material, Certificate, NDT, Report
  final String entityId;
  final String action; // CREATE, UPDATE, DELETE, EXPORT, RESTORE
  final String summary;
  final String performedBy;
  final String timestamp;

  const ChangeHistoryEntry({
    required this.id,
    required this.projectId,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.summary,
    required this.performedBy,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'project_id': projectId,
        'entity_type': entityType,
        'entity_id': entityId,
        'action': action,
        'summary': summary,
        'performed_by': performedBy,
        'timestamp': timestamp,
      };

  factory ChangeHistoryEntry.fromMap(Map<String, dynamic> map) =>
      ChangeHistoryEntry(
        id: map['id'] as String,
        projectId: map['project_id'] as String? ?? '',
        entityType: map['entity_type'] as String? ?? '',
        entityId: map['entity_id'] as String? ?? '',
        action: map['action'] as String? ?? '',
        summary: map['summary'] as String? ?? '',
        performedBy: map['performed_by'] as String? ?? '',
        timestamp: map['timestamp'] as String? ?? '',
      );
}
