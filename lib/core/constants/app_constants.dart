class AppConstants {
  static const String appName = 'Q-Inspect';
  static const String appSubtitle = 'QA/QC Inspection & NDT Report System';
  static const String dbName = 'q_inspect_v1.db';
  static const int dbVersion = 1;

  // Inspection Statuses
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusAccept = 'Accept';
  static const String statusReject = 'Reject';
  static const String statusHold = 'Hold';
  static const String statusRepairRequired = 'Repair Required';
  static const String statusReinspectionRequired = 'Re-inspection Required';
  static const String statusDraft = 'Draft';

  static const List<String> materialStatuses = [
    statusPending,
    statusInProgress,
    statusAccept,
    statusHold,
    statusReject,
  ];

  static const List<String> ndtStatuses = [
    statusPending,
    statusInProgress,
    statusAccept,
    statusReject,
    statusRepairRequired,
    statusReinspectionRequired,
    statusHold,
  ];

  static const List<String> checklistOptions = [
    'Accept',
    'Reject',
    'Hold',
    'Not Applicable',
  ];

  static const List<String> defaultPhysicalChecklistItems = [
    'Surface Condition',
    'Corrosion / Rust',
    'Scratch',
    'Dent',
    'Deformation',
    'Crack',
    'Material Cleanliness',
    'Marking Condition',
    'Dimension Condition',
    'Other Findings',
  ];

  // Photo Categories for Material Inspection
  static const String photoCatQuantity = 'Quantity';
  static const String photoCatPhysical = 'Physical';
  static const String photoCatHeatNumber = 'Heat Number';
  static const String photoCatCertificate = 'Certificate';
  static const String photoCatAdditional = 'Additional';

  static const List<String> mandatoryMaterialPhotoCategories = [
    photoCatQuantity,
    photoCatPhysical,
    photoCatHeatNumber,
    photoCatCertificate,
  ];

  // Photo Categories for NDT Joint
  static const String ndtPhotoBefore = 'Before';
  static const String ndtPhotoAfter = 'After';

  // Verification Results
  static const String verifyMatch = 'MATCH';
  static const String verifyNotMatch = 'NOT MATCH';
  static const String verifyNotVerified = 'NOT VERIFIED';
}
