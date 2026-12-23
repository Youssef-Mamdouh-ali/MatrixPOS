import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_fonts.dart';

class ReceiptWidgets {
  ReceiptWidgets._();

  static String formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} $hour:$minute';
  }

  static String money(double value) => value.toStringAsFixed(2);

  static pw.Widget header(PdfFonts f, String documentTitle) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 2),
        pw.Text(
          AppStrings.appName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: f.bold, fontSize: 16),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          documentTitle,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: f.regular, fontSize: 11),
        ),
        pw.SizedBox(height: 6),
        pw.Divider(thickness: 0.7),
      ],
    );
  }

  static pw.Widget infoRow(PdfFonts f, String title, String value) {
    return pw.Row(
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.Text(
            title,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(font: f.bold, fontSize: 9),
          ),
        ),
        pw.SizedBox(width: 5),
        pw.Expanded(
          flex: 3,
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.left,
            style: pw.TextStyle(font: f.regular, fontSize: 9),
          ),
        ),
      ],
    );
  }

  static pw.Widget info(PdfFonts f, List<MapEntry<String, String>> rows) {
    final children = <pw.Widget>[];

    for (var i = 0; i < rows.length; i++) {
      if (i > 0) children.add(pw.SizedBox(height: 5));
      children.add(infoRow(f, rows[i].key, rows[i].value));
    }

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 1, vertical: 2),
      child: pw.Column(children: children),
    );
  }

  static pw.Widget table(
      PdfFonts f, {
        required List<String> headers,
        required List<List<String>> rows,
        required List<double> columnFlex,
      }) {
    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: rows,
      headerStyle: pw.TextStyle(font: f.bold, fontSize: 8),
      cellStyle: pw.TextStyle(font: f.regular, fontSize: 8),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellAlignment: pw.Alignment.center,
      headerAlignment: pw.Alignment.center,
      border: pw.TableBorder.all(width: 0.5, color: PdfColors.black),
      cellPadding: const pw.EdgeInsets.symmetric(horizontal: 1.5, vertical: 4),
      columnWidths: {
        for (var i = 0; i < columnFlex.length; i++)
          i: pw.FlexColumnWidth(columnFlex[i]),
      },
    );
  }

  static pw.Widget totalRow(PdfFonts f, String title, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(title, style: pw.TextStyle(font: f.regular, fontSize: 9)),
        pw.Text(value, style: pw.TextStyle(font: f.bold, fontSize: 9)),
      ],
    );
  }

  static pw.Widget grandTotal(PdfFonts f, String title, String value) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(title, style: pw.TextStyle(font: f.bold, fontSize: 12)),
            pw.Text(value, style: pw.TextStyle(font: f.bold, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  static pw.Widget footer(PdfFonts f) {
    return pw.Column(
      children: [
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 5),
        pw.Text(
          AppStrings.pdfThanks,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: f.bold, fontSize: 10),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          AppStrings.appName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: f.regular, fontSize: 8),
        ),
      ],
    );
  }

  static pw.Page buildPage({
    required PdfPageFormat format,
    required PdfFonts fonts,
    required pw.Widget header,
    required pw.Widget info,
    required pw.Widget table,
    required pw.Widget totals,
  }) {
    throw UnimplementedError('use buildDocument');
  }

  static pw.MultiPage multiPage({
    required PdfPageFormat format,
    required PdfFonts fonts,
    required pw.Widget header,
    required pw.Widget info,
    required pw.Widget table,
    required pw.Widget totals,
  }) {
    return pw.MultiPage(
      pageFormat: format,
      textDirection: pw.TextDirection.rtl,
      theme: fonts.theme,
      build: (context) => [
        header,
        pw.SizedBox(height: 8),
        info,
        pw.SizedBox(height: 8),
        table,
        pw.SizedBox(height: 10),
        totals,
        pw.SizedBox(height: 12),
        footer(fonts),
      ],
    );
  }
}