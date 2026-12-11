# Q-Inspect — QA/QC Inspection & NDT Report Management System

Q-Inspect is an **offline-first** Flutter/Dart application for industrial Quality Assurance & Quality Control (QA/QC), Material Receiving Inspection, Material Test Certificate (MTC) Verification, and Non-Destructive Testing (NDT) Liquid Penetrant Testing (PT).

## Key Features
- **Offline-First SQLite Architecture**: Full relational database with strict `project_id`, `material_id`, and `joint_id` isolation. Optional Cloud Sync is configurable in Settings.
- **Dual View Mode (Spreadsheet + Detail View)**: Interactive Excel-style table with inline editing, search, filter, copy/paste rows, and photo cells—synchronized in real time with the full Detail Form View.
- **AI Material List Generator (OCR & Table Parser)**: Import JPG/JPEG/PNG (via MLKit on-device OCR on Android/iOS), XLSX, DOCX, CSV, or PDF with an editable verification table before generating checklists.
- **4 Mandatory Material Photo Categories**: Quantity, Physical Condition, Heat Number, and Material Certificate (+ Additional) stored at full resolution in project-isolated folders.
- **Material Certificate (MTC) Verification**: Link 1 MTC to multiple materials without file duplication and compare Material List vs. Actual Material vs. Certificate.
- **NDT Penetrant Test (PT)**: Full PT consumables/parameters, Joint Identification, mandatory Before & After photos (side-by-side in reports), and NDT Evaluation.
- **Multi-Format Report Export**: Generate customizable **PDF**, **Excel (.xlsx)**, and editable **Word (.docx)** reports.
- **Full Backup & Restore**: Portable `.zip` export/import of the SQLite database plus all original photos, certificates, and reports.

## Quick Build via GitHub Actions (APK, Web, Windows)
Push this repository to GitHub and run the included `.github/workflows/build-apk.yml` workflow to automatically generate:
- `q-inspect-android-apk` (installable `.apk`)
- `q-inspect-web` (web bundle)
- `q-inspect-windows` (Windows desktop executable)

See `docs/INSTALLATION_GUIDE.md`, `docs/USER_GUIDE.md`, and `docs/ARCHITECTURE.md` for full details.
