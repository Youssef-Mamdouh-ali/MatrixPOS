import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/stats_repository.dart';
import 'statistics_state.dart';

class StatisticsCubit extends Cubit<StatisticsState> {
  final StatsRepository _repository;

  int _requestId = 0;

  StatisticsCubit({required StatsRepository repository})
      : _repository = repository,
        super(StatisticsState.today()) {
    load();
  }

  Future<void> load() async {
    final id = ++_requestId;

    emit(state.copyWith(isLoading: true, clearError: true));

    final result = await _repository.getStatistics(
      from: state.from,
      to: state.to,
    );

    if (isClosed || id != _requestId) return;

    if (result.isSuccess) {
      emit(state.copyWith(isLoading: false, summary: result.dataOrNull));
    } else {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: result.errorOrNull ?? AppStrings.statsLoadFailed,
        ),
      );
    }
  }

  Future<void> refresh() => load();

  Future<void> selectToday() {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);

    emit(state.copyWith(period: StatsPeriod.today, from: day, to: day));
    return load();
  }

  Future<void> selectYesterday() {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day - 1);

    emit(state.copyWith(period: StatsPeriod.yesterday, from: day, to: day));
    return load();
  }

  Future<void> selectWeek() {
    final now = DateTime.now();

    emit(
      state.copyWith(
        period: StatsPeriod.week,
        from: DateTime(now.year, now.month, now.day - 6),
        to: DateTime(now.year, now.month, now.day),
      ),
    );
    return load();
  }

  Future<void> selectMonth() {
    final now = DateTime.now();

    emit(
      state.copyWith(
        period: StatsPeriod.month,
        from: DateTime(now.year, now.month, 1),
        to: DateTime(now.year, now.month + 1, 0),
      ),
    );
    return load();
  }

  Future<void> selectRange(DateTime from, DateTime to) {
    emit(state.copyWith(period: StatsPeriod.custom, from: from, to: to));
    return load();
  }
}