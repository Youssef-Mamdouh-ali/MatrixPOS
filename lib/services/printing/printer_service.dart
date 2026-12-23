import 'dart:typed_data';

import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/errors/failure.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

import '../../data/models/invoice.dart';
import '../../data/models/purchase_invoice.dart';
import '../../data/models/sales_return.dart';
import '../../data/repositories/settings_repository.dart';
import 'purchase_invoice_pdf.dart';
import 'sales_invoice_pdf.dart';
import 'sales_return_pdf.dart';

enum PrinterPaperSize {
  mm58,
  mm72,
}

class PrinterService {
  PrinterService._();

  static final PrinterService instance = PrinterService._();

  PrinterPaperSize paperSize = PrinterPaperSize.mm72;
  double shiftMm = 0;

  Printer? _selectedPrinter;

  static const _keyPaperSize = 'printer_paper_size';
  static const _keyShift = 'printer_shift_mm';

  Future<void> loadSettings(SettingsRepository repository) async {
    final size = (await repository.get(_keyPaperSize)).dataOrNull;
    final shift = (await repository.get(_keyShift)).dataOrNull;

    if (size == 'mm58') paperSize = PrinterPaperSize.mm58;
    if (size == 'mm72') paperSize = PrinterPaperSize.mm72;

    final parsed = double.tryParse(shift ?? '');
    if (parsed != null) shiftMm = parsed.clamp(-5.0, 5.0).toDouble();
  }

  Future<bool> updateSettings(
      SettingsRepository repository, {
        required PrinterPaperSize size,
        required double shift,
      }) async {
    paperSize = size;
    shiftMm = shift;

    final a = await repository.set(_keyPaperSize, size.name);
    final b = await repository.set(_keyShift, shift.toString());

    return a.isSuccess && b.isSuccess;
  }

  PdfPageFormat get pageFormat {
    final bool is58 = paperSize == PrinterPaperSize.mm58;

    final double paperWidth = is58 ? 58 : 72;
    final double printableWidth = is58 ? 48 : 68;
    final double sideMargin = (paperWidth - printableWidth) / 2;

    final double leftMargin =
    (sideMargin - shiftMm).clamp(0.0, 20.0).toDouble();
    final double rightMargin =
    (sideMargin + shiftMm).clamp(0.0, 20.0).toDouble();

    return PdfPageFormat(
      paperWidth * PdfPageFormat.mm,
      250 * PdfPageFormat.mm,
      marginLeft: leftMargin * PdfPageFormat.mm,
      marginRight: rightMargin * PdfPageFormat.mm,
      marginTop: 3 * PdfPageFormat.mm,
      marginBottom: 3 * PdfPageFormat.mm,
    );
  }

  Future<Printer> _getPrinter() async {
    final cached = _selectedPrinter;
    if (cached != null && cached.isAvailable) return cached;

    final printers = await Printing.listPrinters();

    if (printers.isEmpty) {
      throw PrinterFailure(AppStrings.printerNotFound);
    }

    for (final printer in printers) {
      if (printer.isDefault && printer.isAvailable) {
        return _selectedPrinter = printer;
      }
    }

    for (final printer in printers) {
      if (printer.isAvailable) return _selectedPrinter = printer;
    }

    throw PrinterFailure(AppStrings.printerUnavailable);
  }

  void clearSelectedPrinter() {
    _selectedPrinter = null;
  }

  Future<void> _send(List<int> bytes, String documentName) async {
    final printer = await _getPrinter();
    final pdfBytes = Uint8List.fromList(bytes);

    final result = await Printing.directPrintPdf(
      printer: printer,
      name: documentName,
      format: pageFormat,
      usePrinterSettings: true,
      onLayout: (format) async => pdfBytes,
    );

    if (!result) {
      throw PrinterFailure(AppStrings.printerSendFailed);
    }
  }

  Future<Uint8List> generateInvoicePdf(Invoice invoice) async =>
      Uint8List.fromList(await SalesInvoicePdf.build(invoice, pageFormat));

  Future<Uint8List> generatePurchaseInvoicePdf(PurchaseInvoice invoice) async =>
      Uint8List.fromList(await PurchaseInvoicePdf.build(invoice, pageFormat));

  Future<Uint8List> generateSalesReturnPdf(SalesReturn salesReturn) async =>
      Uint8List.fromList(await SalesReturnPdf.build(salesReturn, pageFormat));

  Future<void> generateAndPrintInvoice(Invoice invoice) async {
    await _send(
      await SalesInvoicePdf.build(invoice, pageFormat),
      AppStrings.pdfDocName(AppStrings.pdfSalesInvoice, invoice.invoiceNumber),
    );
  }

  Future<void> generateAndPrintPurchaseInvoice(PurchaseInvoice invoice) async {
    await _send(
      await PurchaseInvoicePdf.build(invoice, pageFormat),
      AppStrings.pdfDocName(
        AppStrings.pdfPurchaseInvoice,
        invoice.invoiceNumber,
      ),
    );
  }

  Future<void> generateAndPrintSalesReturn(SalesReturn salesReturn) async {
    await _send(
      await SalesReturnPdf.build(salesReturn, pageFormat),
      AppStrings.pdfDocName(
        AppStrings.pdfSalesReturn,
        salesReturn.returnNumber,
      ),
    );
  }
}