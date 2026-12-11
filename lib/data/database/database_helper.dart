import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../../core/constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  /// Allows unit tests to inject an in-memory database.
  Future<void> initForTesting(Database db) async {
    _db = db;
    await _onCreate(db, AppConstants.dbVersion);
  }

  Future<Database> _initDatabase() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final dbDir = Directory(p.join(docsDir.path, 'QInspect', 'database'));
    if (!await dbDir.exists()) {
      await dbDir.create(recursive: true);
    }
    final dbPath = p.join(dbDir.path, AppConstants.dbName);

    return openDatabase(
      dbPath,
      version: AppConstants.dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS projects (
        id TEXT PRIMARY KEY,
        project_name TEXT NOT NULL,
        project_number TEXT NOT NULL,
        client_owner TEXT,
        contractor TEXT,
        vendor_manufacturer TEXT,
        project_location TEXT,
        project_start_date TEXT,
        project_description TEXT,
        is_archived INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS material_certificates (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        certificate_number TEXT NOT NULL,
        manufacturer TEXT,
        heat_number TEXT,
        material_description TEXT,
        material_grade TEXT,
        material_specification TEXT,
        size TEXT,
        chemical_composition TEXT,
        mechanical_properties TEXT,
        tensile_strength TEXT,
        yield_strength TEXT,
        elongation TEXT,
        hardness TEXT,
        file_path TEXT,
        file_name TEXT,
        document_reference TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS material_items (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        material_code TEXT NOT NULL,
        item_number TEXT,
        material_description TEXT,
        material_type TEXT,
        material_grade TEXT,
        material_specification TEXT,
        size_dimension TEXT,
        nominal_thickness TEXT,
        document_quantity REAL DEFAULT 0,
        actual_quantity REAL DEFAULT 0,
        unit TEXT,
        heat_number_doc TEXT,
        heat_number_actual TEXT,
        heat_verification_result TEXT,
        certificate_id TEXT,
        certificate_number TEXT,
        drawing_number TEXT,
        po_number TEXT,
        do_number TEXT,
        manufacturer TEXT,
        country_of_origin TEXT,
        inspection_date TEXT,
        inspection_location TEXT,
        inspector_name TEXT,
        inspection_status TEXT,
        remarks TEXT,
        checklist_json TEXT,
        docs_confirmed INTEGER DEFAULT 0,
        needs_ocr_review INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS material_photos (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        material_id TEXT NOT NULL,
        category TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_name TEXT NOT NULL,
        caption TEXT,
        remarks TEXT,
        timestamp TEXT NOT NULL,
        needs_review INTEGER DEFAULT 0,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
        FOREIGN KEY (material_id) REFERENCES material_items(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS certificate_verifications (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        material_id TEXT NOT NULL,
        certificate_id TEXT NOT NULL,
        rows_json TEXT NOT NULL,
        overall_result TEXT,
        verified_by TEXT,
        verified_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ndt_inspections (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        equipment_name TEXT,
        equipment_number TEXT,
        vessel_number TEXT,
        inspection_date TEXT,
        inspection_location TEXT,
        material_specification TEXT,
        welding_process TEXT,
        inspection_standard TEXT,
        inspection_procedure TEXT,
        penetrant_type TEXT,
        developer_type TEXT,
        cleaner_type TEXT,
        penetrant_batch_number TEXT,
        developer_batch_number TEXT,
        cleaner_batch_number TEXT,
        inspector_name TEXT,
        inspector_qualification TEXT,
        ambient_temperature TEXT,
        surface_temperature TEXT,
        dwell_time TEXT,
        development_time TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS ndt_joints (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        ndt_inspection_id TEXT NOT NULL,
        joint_code TEXT NOT NULL,
        item_no INTEGER DEFAULT 1,
        joint_number TEXT,
        vessel_number TEXT,
        joint_location TEXT,
        weld_type TEXT,
        weld_size TEXT,
        material_specification TEXT,
        inspection_date TEXT,
        type_of_indication TEXT,
        location_of_indication TEXT,
        size_of_indication TEXT,
        indication_relevance TEXT,
        evaluation_result TEXT,
        acceptance_criteria TEXT,
        inspection_status TEXT,
        remarks TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
        FOREIGN KEY (ndt_inspection_id) REFERENCES ndt_inspections(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS joint_photos (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        joint_id TEXT NOT NULL,
        category TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_name TEXT NOT NULL,
        caption TEXT,
        remarks TEXT,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
        FOREIGN KEY (joint_id) REFERENCES ndt_joints(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS inspection_reports (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        report_number TEXT NOT NULL,
        report_type TEXT NOT NULL,
        format TEXT NOT NULL,
        file_path TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS inspector_profiles (
        id TEXT PRIMARY KEY,
        name TEXT,
        qualification TEXT,
        company TEXT,
        signature_base64 TEXT,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS change_history (
        id TEXT PRIMARY KEY,
        project_id TEXT,
        entity_type TEXT NOT NULL,
        entity_id TEXT NOT NULL,
        action TEXT NOT NULL,
        summary TEXT,
        performed_by TEXT,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS custom_checklists (
        id TEXT PRIMARY KEY,
        project_id TEXT NOT NULL,
        items_json TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
