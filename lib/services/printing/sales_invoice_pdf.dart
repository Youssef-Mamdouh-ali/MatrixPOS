import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/invoice.dart';
import 'pdf_fonts.dart';
import 'receipt_widgets.dart';

class SalesInvoicePdf {
  SalesInvoicePdf._();

  static Future<List<int>> build(Invoice invoice, PdfPageFormat format) async {
    final f = await PdfFonts.load();
    final pdf = pw.Document();

    final remaining = invoice.total - invoice.paidAmount;

    pdf.addPage(
      ReceiptWidgets.multiPage(
        format: format,
        fonts: f,
        header: ReceiptWidgets.header(f, AppStrings.pdfSalesInvoice),
        info: ReceiptWidgets.info(f, [
          MapEntry(AppStrings.pdfInvoiceNumber, invoice.invoiceNumber),
          MapEntry(AppStrings.date, ReceiptWidgets.formatDate(invoice.date)),
        ]),
        table: ReceiptWidgets.table(
          f,
          headers: [
            AppStrings.pdfProduct,
            AppStrings.pdfQuantity,
            AppStrings.price,
            AppStrings.total,
          ],
          rows: [
            for (final item in invoice.items)
              [
                item.productName,
                item.quantity.toString(),
                ReceiptWidgets.money(item.unitPrice),
                ReceiptWidgets.money(item.subtotal),
              ],
          ],
          columnFlex: const [2.8, 0.9, 1.2, 1.4],
        ),
        totals: pw.Column(
          children: [
            ReceiptWidgets.totalRow(
              f,
              AppStrings.total,
              ReceiptWidgets.money(invoice.total),
            ),
            if (invoice.discount > 0) ...[
              pw.SizedBox(height: 4),
              ReceiptWidgets.totalRow(
                f,
                AppStrings.discount,
                ReceiptWidgets.money(invoice.discount),
              ),
            ],
            pw.SizedBox(height: 4),
            ReceiptWidgets.totalRow(
              f,
              AppStrings.paid,
              ReceiptWidgets.money(invoice.paidAmount),
            ),
            pw.SizedBox(height: 4),
            ReceiptWidgets.totalRow(
              f,
              AppStrings.remaining,
              ReceiptWidgets.money(remaining),
            ),
            ReceiptWidgets.grandTotal(
              f,
              AppStrings.pdfInvoiceTotal,
              ReceiptWidgets.money(invoice.total),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }
}