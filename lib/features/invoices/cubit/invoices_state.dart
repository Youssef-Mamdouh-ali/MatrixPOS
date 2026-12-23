import '../../../core/constants/app_strings.dart';
import '../../../data/models/invoice.dart';

enum InvoiceFilter {
  all,
  today,
  yesterday,
  thisWeek,
  thisMonth,
}

extension InvoiceFilterLabel on InvoiceFilter {
  String get label => switch (this) {
        InvoiceFilter.all => AppStrings.filterAll,
        InvoiceFilter.today => AppStrings.filterToday,
        InvoiceFilter.yesterday => AppStrings.filterYesterday,
        InvoiceFilter.thisWeek => AppStrings.filterThisWeek,
        InvoiceFilter.thisMonth => AppStrings.filterThisMonth,
      };
}

class InvoicesState {
  final List<Invoice> invoices;
  final double total;
  final bool isLoading;
  final String? errorMessage;
  final InvoiceFilter currentFilter;
  final String query;

  const InvoicesState({
    this.invoices = const [],
    this.total = 0,
    this.isLoading = false,
    this.errorMessage,
    this.currentFilter = InvoiceFilter.today,
    this.query = '',
  });

  List<Invoice> get visibleInvoices => query.isEmpty
      ? invoices
      : invoices.where((i) => i.invoiceNumber.contains(query)).toList();

  InvoicesState copyWith({
    List<Invoice>? invoices,
    double? total,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    InvoiceFilter? currentFilter,
    String? query,
  }) {
    return InvoicesState(
      invoices: invoices ?? this.invoices,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      currentFilter: currentFilter ?? this.currentFilter,
      query: query ?? this.query,
    );
  }
}
