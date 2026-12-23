import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/purchase_invoice.dart';
import 'pdf_fonts.dart';
import 'receipt_widgets.dart';

class PurchaseInvoicePdf {
  PurchaseInvoicePdf._();

  static Future<List<int>> build(
      PurchaseInvoice invoice,
      PdfPageFormat format,
      ) async {
    final f = await PdfFonts.load();
    final pdf = pw.Document();

    final subtotal = invoice.total + invoice.discount;
    final remaining = invoice.total - invoice.paidAmount;

    pdf.addPage(
      ReceiptWidgets.multiPage(
        format: format,
        fonts: f,
        header: ReceiptWidgets.header(f, AppStrings.pdfPurchaseInvoice),
        info: ReceiptWidgets.info(f, [
          MapEntry(AppStrings.pdfInvoiceNumber, invoice.invoiceNumber),
          MapEntry(AppStrings.date, ReceiptWidgets.formatDate(invoice.date)),
        ]),
        table: ReceiptWidgets.table(
          f,
          headers: [
            AppStrings.pdfProduct,
            AppStrings.pdfQuantity,
            AppStrings.pdfCostPrice,
            AppStrings.total,
          ],
          rows: [
            for (final item in invoice.items)
              [
                item.productName,
                item.quantity.toString(),
                ReceiptWidgets.money(item.unitCost),
                ReceiptWidgets.money(item.subtotal),
              ],
          ],
          columnFlex: const [2.5, 0.8, 1.4, 1.4],
        ),
        totals: pw.Column(
          children: [
            ReceiptWidgets.totalRow(
              f,
              AppStrings.purchasesSubtotal,
              ReceiptWidgets.money(subtotal),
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
              AppStrings.total,
              ReceiptWidgets.money(invoice.total),
            ),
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