import 'dart:typed_data';
import 'package:excel/excel.dart' as xl;
import 'package:web/web.dart' as web;
import 'dart:js_interop';
import '../models/registration_model.dart';
import '../models/form_field_def_model.dart';

/// Builds a real .xlsx file in the browser (no server involved) from a
/// list of registrations, and triggers a normal browser download - the
/// same experience as clicking "Export" on any spreadsheet site.
class ExcelExportService {
  ExcelExportService._();

  static void exportRegistrations({
    required String fileName,
    required List<Registration> registrations,
    required List<FormFieldDef> customFields,
  }) {
    final workbook = xl.Excel.createExcel();
    final sheet = workbook['Registrations'];
    workbook.delete('Sheet1');

    final headers = [
      'Full Name',
      'Email',
      'Roll Number',
      'Submitted At',
      ...customFields.map((f) => f.label),
    ];
    sheet.appendRow(headers.map((h) => xl.TextCellValue(h)).toList());

    for (final r in registrations) {
      final row = <xl.CellValue>[
        xl.TextCellValue(r.fullName),
        xl.TextCellValue(r.email),
        xl.TextCellValue(r.rollNumber),
        xl.TextCellValue(r.submittedAt?.toIso8601String() ?? ''),
        ...customFields
            .map((f) => xl.TextCellValue('${r.responses[f.label] ?? ''}')),
      ];
      sheet.appendRow(row);
    }

    final bytes = workbook.save();
    if (bytes == null) return;
    _downloadBytes(Uint8List.fromList(bytes), fileName);
  }

  static void _downloadBytes(Uint8List bytes, String fileName) {
    final blob = web.Blob(
      [bytes.toJS].toJS,
      web.BlobPropertyBag(
        type:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      ),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.HTMLAnchorElement()
      ..href = url
      ..download = fileName
      ..style.display = 'none';
    web.document.body!.appendChild(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }
}
