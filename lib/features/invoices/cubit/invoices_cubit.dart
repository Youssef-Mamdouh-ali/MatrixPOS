import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_strings.dart';
import '../../../data/models/invoice.dart';
import '../../../data/repositories/invoice_repository.dart';
import 'invoices_state.dart';

class InvoicesCubit extends Cubit<InvoicesState> {
  final InvoiceRepository _repository;

  int _requestId = 0;

  InvoicesCubit({required InvoiceRepository repository})
      : _repository = repository,
        super(const InvoicesState()) {
    loadInvoices();
  }

  Future<void> loadInvoices() async {
    final id = ++_requestId;
    emit(state.copyWith(isLoading: true, clearError: true));

    final (from, to) = _range(state.currentFilter);
    final result = await _repository.getAll(from: from, to: to);

    if (isClosed || id != _requestId) return;

    if (result.isSuccess) {
      final invoices = result.dataOrNull ?? [];
      emit(
        state.copyWith(
          invoices: invoices,
          total: invoices.fold<double>(0, (sum, i) => sum + i.total),
          isLoading: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          invoices: const [],
          total: 0,
          isLoading: false,
          errorMessage: result.errorOrNull ?? AppStrings.invoicesLoadFailed,
        ),
      );
    }
  }

  Future<void> refreshInvoices() => loadInvoices();

  Future<void> setFilter(InvoiceFilter filter) async {
    if (state.currentFilter == filter) return;
    emit(state.copyWith(currentFilter: filter));
    await loadInvoices();
  }

  void search(String query) => emit(state.copyWith(query: query.trim()));

  Future<List<InvoiceItem>?> getInvoiceItems(int invoiceId) async {
    final result = await _repository.getItems(invoiceId);
    return result.dataOrNull;
  }

  (DateTime?, DateTime?) _range(InvoiceFilter filter) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    return switch (filter) {
      InvoiceFilter.all => (null, null),
      InvoiceFilter.today => (today, tomorrow),
      InvoiceFilter.yesterday => (
          DateTime(now.year, now.month, now.day - 1),
          today,
        ),
      InvoiceFilter.thisWeek => (
          DateTime(now.year, now.month, now.day - (now.weekday - 1)),
          tomorrow,
        ),
      InvoiceFilter.thisMonth => (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 1),
        ),
    };
  }
}
