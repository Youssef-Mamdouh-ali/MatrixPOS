import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_icon_badge.dart';
import 'package:MatrixPOS/core/widgets/page_header.dart';
import 'package:flutter/material.dart';

import '../../security/pin_dialog.dart';
import '../../security/security_strings.dart';
import '../widgets/printer_settings_dialog.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openPrinterSettings(BuildContext context) async {
    final saved = await showPrinterSettingsDialog(context);

    if (saved && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.settingsApplied)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeader(
                large: true,
                icon: Icons.settings_rounded,
                title: AppStrings.navSettings,
                subtitle: AppStrings.settingsSubtitle,
              ),
              const SizedBox(height: 28),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: AppIconBadge(
                    icon: Icons.print_rounded,
                    size: 54,
                    iconSize: 28,
                    background: AppColors.primary.withValues(alpha: 0.10),
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    AppStrings.settingsPrinter,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(AppStrings.settingsPrinterHint),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => _openPrinterSettings(context),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: AppIconBadge(
                    icon: Icons.lock_outline_rounded,
                    size: 54,
                    iconSize: 28,
                    background: AppColors.primary.withValues(alpha: 0.10),
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    SecurityStrings.adminTitle,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(SecurityStrings.settingsHint),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => changeStatsPin(context),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(20),
                  leading: AppIconBadge(
                    icon: Icons.badge_outlined,
                    size: 54,
                    iconSize: 28,
                    background: AppColors.primary.withValues(alpha: 0.10),
                    color: AppColors.primary,
                  ),
                  title: const Text(
                    SecurityStrings.cashierTitle,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(SecurityStrings.cashierHint),
                  ),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => manageCashierPin(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
