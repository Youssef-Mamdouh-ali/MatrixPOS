import '../../../data/models/statistics_summary.dart';

enum StatsPeriod { today, yesterday, week, month, custom }

class StatisticsState {
  final StatsPeriod period;
  final DateTime from;
  final DateTime to;
  final bool isLoading;
  final StatisticsSummary? summary;
  final String? errorMessage;

  const StatisticsState({
    required this.period,
    required this.from,
    required this.to,
    this.isLoading = false,
    this.summary,
    this.errorMessage,
  });

  factory StatisticsState.today() {
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    return StatisticsState(period: StatsPeriod.today, from: day, to: day);
  }

  bool get isSingleDay =>
      from.year == to.year && from.month == to.month && from.day == to.day;

  StatisticsState copyWith({
    StatsPeriod? period,
    DateTime? from,
    DateTime? to,
    bool? isLoading,
    StatisticsSummary? summary,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StatisticsState(
      period: period ?? this.period,
      from: from ?? this.from,
      to: to ?? this.to,
      isLoading: isLoading ?? this.isLoading,
      summary: summary ?? this.summary,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}