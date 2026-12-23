import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'app_icon_badge.dart';

class PageHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> actions;

  final bool large;

  const PageHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actions = const [],
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final heading = Row(
      children: [
        AppIconBadge(
          icon: icon,
          size: 52,
          iconSize: 28,
          background: AppColors.primary.withValues(alpha: 0.1),
          color: AppColors.primary,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: large
                    ? AppTextStyles.pageTitle
                    : AppTextStyles.headerTitle,
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: AppTextStyles.subtitle),
            ],
          ),
        ),
      ],
    );

    if (actions.isEmpty) return heading;

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttons = Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        );

        if (constraints.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [heading, const SizedBox(height: 10), buttons],
          );
        }

        return Row(
          children: [
            Expanded(child: heading),
            const SizedBox(width: 10),
            buttons,
          ],
        );
      },
    );
  }
}