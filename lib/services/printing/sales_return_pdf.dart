import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../data/models/sales_return.dart';
import 'pdf_fonts.dart';
import 'receipt_widgets.dart';

class SalesReturnPdf {
  SalesReturnPdf._();

  static Future<List<int>> build(
      SalesReturn salesReturn,
      PdfPageFormat format,
      ) async {
    final f = await PdfFonts.load();
    final pdf = pw.Document();

    final reason = salesReturn.reason?.trim() ?? '';

    pdf.addPage(
      ReceiptWidgets.multiPage(
        format: format,
        fonts: f,
        header: ReceiptWidgets.header(f, AppStrings.pdfSalesReturn),
        info: ReceiptWidgets.info(f, [
          MapEntry(AppStrings.pdfReturnNumber, salesReturn.returnNumber),
          MapEntry(
            AppStrings.date,
            ReceiptWidgets.formatDate(salesReturn.date),
          ),
          if (salesReturn.originalInvoiceId != null)
            MapEntry(
              AppStrings.pdfOriginalInvoice,
              salesReturn.originalInvoiceId.toString(),
            ),
          if (reason.isNotEmpty) MapEntry(AppStrings.pdfReturnReason, reason),
        ]),
        table: ReceiptWidgets.table(
          f,
          headers: [
            AppStrings.pdfProduct,
            AppStrings.pdfQuantity,
            AppStrings.pdfSellPrice,
            AppStrings.total,
          ],
          rows: [
            for (final item in salesReturn.items)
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
              AppStrings.returnsTotal,
              ReceiptWidgets.money(salesReturn.total),
            ),
            ReceiptWidgets.grandTotal(
              f,
              AppStrings.pdfRefundTotal,
              ReceiptWidgets.money(salesReturn.total),
            ),
          ],
        ),
      ),
    );

    return pdf.save();
  }
}