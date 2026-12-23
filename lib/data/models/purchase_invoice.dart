class PurchaseInvoiceItem {
  final int? id;
  final int? invoiceId;
  final int productId;
  final String productName;
  final int quantity;
  final double unitCost;
  final double subtotal;

  PurchaseInvoiceItem({
    this.id,
    this.invoiceId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitCost,
  }) : subtotal = quantity * unitCost;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_cost': unitCost,
      'subtotal': subtotal,
    };
  }

  factory PurchaseInvoiceItem.fromMap(
    Map<String, dynamic> map,
  ) {
    return PurchaseInvoiceItem(
      id: map['id'] as int?,
      invoiceId: map['invoice_id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      quantity: map['quantity'] as int,
      unitCost: (map['unit_cost'] as num).toDouble(),
    );
  }
}

class PurchaseInvoice {
  final int? id;
  final String invoiceNumber;
  final int? supplierId;
  final DateTime date;
  final double total;
  final double discount;
  final double paidAmount;
  final List<PurchaseInvoiceItem> items;

  PurchaseInvoice({
    this.id,
    required this.invoiceNumber,
    this.supplierId,
    required this.date,
    required this.total,
    this.discount = 0,
    required this.paidAmount,
    this.items = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_number': invoiceNumber,
      'supplier_id': supplierId,
      'date': date.toIso8601String(),
      'total': total,
      'discount': discount,
      'paid_amount': paidAmount,
    };
  }

  factory PurchaseInvoice.fromMap(
    Map<String, dynamic> map,
  ) {
    return PurchaseInvoice(
      id: map['id'] as int?,
      invoiceNumber: map['invoice_number'] as String,
      supplierId: map['supplier_id'] as int?,
      date: DateTime.parse(
        map['date'] as String,
      ),
      total: (map['total'] as num).toDouble(),
      discount: (map['discount'] as num?)?.toDouble() ?? 0,
      paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
    );
  }
}
