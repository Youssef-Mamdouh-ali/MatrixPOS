import 'package:flutter/material.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static const TextStyle pageTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 25,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle headerTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle sectionTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle cardTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle body = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
  );

  static const TextStyle bodyBold = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle subtitle = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12,
  );

  static const TextStyle captionHint = TextStyle(
    color: AppColors.textHint,
    fontSize: 11,
  );

  static const TextStyle price = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle amountLarge = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 31,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle statValue = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 21,
    fontWeight: FontWeight.w800,
  );

  static const TextStyle buttonLarge = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle label = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle tableHeader = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle errorText = TextStyle(
    color: AppColors.dangerDark,
    fontWeight: FontWeight.w500,
  );

  @Deprecated('Use AppTextStyles.price')
  static const TextStyle priceEmphasis = price;
}