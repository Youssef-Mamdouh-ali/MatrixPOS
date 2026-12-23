import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/widgets/count_chip.dart';
import 'package:MatrixPOS/core/widgets/page_header.dart';
import 'package:flutter/material.dart';

class CategoriesHeader extends StatelessWidget {
  final int count;

  const CategoriesHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return PageHeader(
      icon: Icons.category_rounded,
      title: AppStrings.categoriesTitle,
      subtitle: AppStrings.categoriesSubtitle,
      actions: [
        CountChip(
          icon: Icons.category_outlined,
          count: count,
          label: AppStrings.categoriesUnit,
        ),
      ],
    );
  }
}