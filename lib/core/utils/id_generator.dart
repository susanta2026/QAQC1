import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

class IdGenerator {
  static const Uuid _uuid = Uuid();

  static String newUuid() => _uuid.v4();

  static String formatMaterialCode(int sequence) {
    return 'MAT-${sequence.toString().padLeft(3, '0')}';
  }

  static String formatJointCode(int sequence) {
    return 'JNT-${sequence.toString().padLeft(3, '0')}';
  }

  static String formatReportNumber(String projectNumber, String typePrefix, int sequence) {
    final cleanProj = projectNumber.replaceAll(RegExp(r'[^A-Za-z0-9\-]'), '').toUpperCase();
    final datePart = DateFormat('yyyyMMdd').format(DateTime.now());
    return 'QI-${cleanProj.isEmpty ? "PRJ" : cleanProj}-$typePrefix-$datePart-${sequence.toString().padLeft(3, '0')}';
  }

  static String nowIso() => DateTime.now().toIso8601String();
}
