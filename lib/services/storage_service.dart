import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:gal/gal.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Manages structured, project-isolated local storage AND saves photos to the device Gallery.
class StorageService {
  static final StorageService instance = StorageService._();
  StorageService._();

  Future<Directory> getRootDir() async {
    final docs = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(docs.path, 'QInspect'));
    if (!await root.exists()) await root.create(recursive: true);
    return root;
  }

  String _safeName(String input) {
    final cleaned = input.replaceAll(RegExp(r'[^A-Za-z0-9_\-\s]'), '_').trim();
    return cleaned.isEmpty ? 'UNNAMED' : cleaned;
  }

  Future<Directory> getProjectDir(String projectNumber, String projectName) async {
    final root = await getRootDir();
    final folderName = _safeName('${projectNumber}_$projectName');
    final dir = Directory(p.join(root.path, 'Projects', folderName));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> _saveToDeviceGalleryIfImage(String filePath) async {
    if (kIsWeb) return;
    if (!(Platform.isAndroid || Platform.isIOS)) return;
    final ext = p.extension(filePath).toLowerCase();
    if (ext != '.jpg' && ext != '.jpeg' && ext != '.png') return;
    try {
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        await Gal.requestAccess(toAlbum: true);
      }
      await Gal.putImage(filePath, album: 'Q-Inspect');
    } catch (_) {
      // Never block inspection workflow if gallery permission is declined
    }
  }

  Future<String> saveMaterialPhotoFile({
    required String sourcePath,
    required String projectNumber,
    required String projectName,
    required String materialCode,
    required String category,
  }) async {
    final projDir = await getProjectDir(projectNumber, projectName);
    final catDir = Directory(p.join(
      projDir.path,
      'Material Inspection',
      _safeName(materialCode),
      _safeName(category),
    ));
    if (!await catDir.exists()) await catDir.create(recursive: true);

    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName =
        '${_safeName(materialCode)}_${_safeName(category)}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(catDir.path, fileName);
    await File(sourcePath).copy(destPath);
    await _saveToDeviceGalleryIfImage(destPath);
    return destPath;
  }

  Future<String> saveJointPhotoFile({
    required String sourcePath,
    required String projectNumber,
    required String projectName,
    required String vesselNumber,
    required String jointCode,
    required String category, // Before or After
  }) async {
    final projDir = await getProjectDir(projectNumber, projectName);
    final vesselFolder =
        vesselNumber.trim().isEmpty ? 'Vessel_Default' : _safeName(vesselNumber);
    final catDir = Directory(p.join(
      projDir.path,
      'NDT Inspection',
      vesselFolder,
      _safeName(jointCode),
      _safeName(category),
    ));
    if (!await catDir.exists()) await catDir.create(recursive: true);

    final ext = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final fileName =
        '${_safeName(jointCode)}_${_safeName(category)}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final destPath = p.join(catDir.path, fileName);
    await File(sourcePath).copy(destPath);
    await _saveToDeviceGalleryIfImage(destPath);
    return destPath;
  }

  Future<String> saveOriginalDocument({
    required String sourcePath,
    required String projectNumber,
    required String projectName,
  }) async {
    final projDir = await getProjectDir(projectNumber, projectName);
    final docDir = Directory(p.join(projDir.path, 'Original Documents'));
    if (!await docDir.exists()) await docDir.create(recursive: true);
    final baseName = p.basename(sourcePath);
    final destPath =
        p.join(docDir.path, '${DateTime.now().millisecondsSinceEpoch}_$baseName');
    await File(sourcePath).copy(destPath);
    return destPath;
  }

  Future<Directory> getReportOutputDir({
    required String projectNumber,
    required String projectName,
    required String format, // PDF, Excel, Word
  }) async {
    final projDir = await getProjectDir(projectNumber, projectName);
    final dir = Directory(p.join(projDir.path, 'Reports', format));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<List<FileSystemEntity>> listProjectFiles(
      String projectNumber, String projectName) async {
    final projDir = await getProjectDir(projectNumber, projectName);
    if (!await projDir.exists()) return [];
    return projDir.listSync(recursive: true).whereType<File>().toList();
  }
}
