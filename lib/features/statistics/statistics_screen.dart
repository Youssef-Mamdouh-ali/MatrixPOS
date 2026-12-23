import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_error_view.dart';
import 'package:MatrixPOS/core/widgets/page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'cubit/statistics_cubit.dart';
import 'cubit/statistics_state.dart';
import 'widgets/statistics_content.dart';
import 'widgets/stats_period_selector.dart';
import '../../core/di/injection.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<StatisticsCubit>(),
      child: const _StatisticsView(),
    );
  }
}

class _StatisticsView extends StatelessWidget {
  const _StatisticsView();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StatisticsCubit>();

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: cubit.refresh,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
              PageHeader(
                icon: Icons.analytics_outlined,
                title: AppStrings.statsTitle,
                subtitle: AppStrings.statsSubtitle,
                actions: [
                  IconButton(
                    tooltip: AppStrings.statsRefresh,
                    onPressed: cubit.refresh,
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [StatsPeriodSelector(), StatsRangeBar()],
              ),
              const SizedBox(height: 16),
              BlocBuilder<StatisticsCubit, StatisticsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Padding(
                      padding: EdgeInsets.all(60),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (state.errorMessage != null) {
                    return Padding(
                      padding: const EdgeInsets.all(40),
                      child: AppErrorView(
                        message: state.errorMessage!,
                        onRetry: cubit.refresh,
                      ),
                    );
                  }

                  final summary = state.summary;

                  if (summary == null) {
                    return const Center(child: Text(AppStrings.statsNoData));
                  }

                  return StatisticsContent(summary: summary);
                },
              ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}