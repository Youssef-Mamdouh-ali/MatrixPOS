import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../daos/stats_dao.dart';
import '../database/app_database.dart';
import '../models/statistics_summary.dart';

class StatsRepository {
  final StatsDao _dao;

  StatsRepository({StatsDao? dao}) : _dao = dao ?? AppDatabase.instance.stats;

  Future<Result<StatisticsSummary>> getStatistics({
    required DateTime from,
    required DateTime to,
  }) =>
      guard(
            () async => StatisticsSummary.fromMap(
          await _dao.getStatistics(from: from, to: to),
        ),
        message: AppStrings.statsLoadFailed,
      );
}