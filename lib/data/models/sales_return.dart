class SalesReturnItem {
  final int? id;
  final int? returnId;
  final int productId;
  final String productName;
  final int quantity;
  final double unitPrice;
  final double unitCost;

  const SalesReturnItem({
    this.id,
    this.returnId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.unitCost = 0,
  });

  double get subtotal => quantity * unitPrice;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'return_id': returnId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'unit_price': unitPrice,
      'unit_cost': unitCost,
      'subtotal': subtotal,
    };
  }

  factory SalesReturnItem.fromMap(Map<String, dynamic> map) {
    return SalesReturnItem(
      id: map['id'] as int?,
      returnId: map['return_id'] as int?,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      quantity: map['quantity'] as int,
      unitPrice: (map['unit_price'] as num).toDouble(),
      unitCost: (map['unit_cost'] as num?)?.toDouble() ?? 0,
    );
  }

  SalesReturnItem copyWith({
    int? id,
    int? returnId,
    int? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
    double? unitCost,
  }) {
    return SalesReturnItem(
      id: id ?? this.id,
      returnId: returnId ?? this.returnId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      unitCost: unitCost ?? this.unitCost,
    );
  }
}

class SalesReturn {
  final int? id;
  final String returnNumber;
  final int? originalInvoiceId;
  final DateTime date;
  final String? reason;
  final List<SalesReturnItem> items;

  const SalesReturn({
    this.id,
    required this.returnNumber,
    this.originalInvoiceId,
    required this.date,
    this.reason,
    required this.items,
  });

  double get total {
    return items.fold<double>(
      0,
          (sum, item) => sum + item.subtotal,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'return_number': returnNumber,
      'original_invoice_id': originalInvoiceId,
      'date': date.toIso8601String(),
      'total': total,
      'reason': reason,
    };
  }

  factory SalesReturn.fromMap(Map<String, dynamic> map) {
    return SalesReturn(
      id: map['id'] as int?,
      returnNumber: map['return_number'] as String,
      originalInvoiceId: map['original_invoice_id'] as int?,
      date: DateTime.parse(map['date'] as String),
      reason: map['reason'] as String?,
      items: const [],
    );
  }

  SalesReturn copyWith({
    int? id,
    String? returnNumber,
    int? originalInvoiceId,
    DateTime? date,
    String? reason,
    List<SalesReturnItem>? items,
  }) {
    return SalesReturn(
      id: id ?? this.id,
      returnNumber: returnNumber ?? this.returnNumber,
      originalInvoiceId: originalInvoiceId ?? this.originalInvoiceId,
      date: date ?? this.date,
      reason: reason ?? this.reason,
      items: items ?? this.items,
    );
  }
}
