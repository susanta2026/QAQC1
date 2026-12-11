# Q-Inspect Architecture & Database Documentation

## 1. Struktur Folder Proyek
- `lib/core/` — Konstanta status/kategori, tema Industrial QC (Navy Blue `#0F2942`), dan generator ID otomatis (`MAT-001`, `JNT-001`, `QI-PRJ-...`).
- `lib/data/database/database_helper.dart` — Schema SQLite relasional dengan 12 tabel dan `PRAGMA foreign_keys = ON`.
- `lib/data/models/` — Model data terstruktur (`ProjectModel`, `MaterialItem`, `MaterialPhoto`, `MaterialCertificate`, `NdtInspection`, `NdtJoint`, `JointPhoto`, `ReportConfig`, `InspectorProfile`, `ChangeHistoryEntry`).
- `lib/data/repositories/q_inspect_repository.dart` — Lapisan akses data terisolasi per `project_id` + pencatatan *change history*.
- `lib/services/` — `StorageService`, `OcrService`, `ReportExportService` (PDF/XLSX/DOCX), `BackupService` (ZIP), dan `SyncService`.
- `lib/providers/app_provider.dart` — *Single source of truth* yang menghubungkan Spreadsheet View dan Detail View tanpa duplikasi data.
- `lib/ui/` — Seluruh layar dan widget responsif untuk HP, tablet, dan laptop.

## 2. Struktur Penyimpanan File Lokal
```
QInspect/
├── database/q_inspect_v1.db
├── Backups/QInspect_Backup_<timestamp>.zip
└── Projects/<ProjectNumber>_<ProjectName>/
    ├── Material Inspection/<MaterialCode>/{Quantity, Physical, Heat Number, Certificate, Additional}/
    ├── NDT Inspection/<VesselNo>/<JointCode>/{Before, After}/
    ├── Reports/{PDF, Excel, Word}/
    └── Original Documents/
```
