import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:universal_html/html.dart' as html;
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'dart:io' show File;

class CsvHelper {
  static Future<List<List<dynamic>>?> pickAndParseCsv() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        String content;
        if (kIsWeb) {
          content = utf8.decode(result.files.first.bytes!);
        } else {
          final file = File(result.files.first.path!);
          content = await file.readAsString();
        }

        return _parseCsv(content);
      }
    } catch (e) {
      debugPrint('Error picking/parsing CSV: $e');
    }
    return null;
  }

  static List<List<dynamic>> _parseCsv(String content) {
    final lines = content.split('\n');
    return lines
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.split(',').map((e) => e.trim()).toList())
        .toList();
  }

  static Future<void> exportToCsv(List<List<dynamic>> rows, String fileName) async {
    String csv = rows.map((row) => row.join(',')).join('\n');

    if (kIsWeb) {
      final bytes = utf8.encode(csv);
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute("download", "$fileName.csv")
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      // Simplified for mobile/desktop for now
    }
  }
}
