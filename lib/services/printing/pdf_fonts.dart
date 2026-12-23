import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

class PdfFonts {
  final pw.Font regular;
  final pw.Font bold;

  const PdfFonts._(this.regular, this.bold);

  static PdfFonts? _cache;

  static Future<PdfFonts> load() async {
    final cached = _cache;
    if (cached != null) return cached;

    final regularData = await rootBundle.load('assets/fonts/Cairo-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/Cairo-Bold.ttf');

    return _cache = PdfFonts._(
      pw.Font.ttf(regularData),
      pw.Font.ttf(boldData),
    );
  }

  pw.ThemeData get theme => pw.ThemeData.withFont(base: regular, bold: bold);
}