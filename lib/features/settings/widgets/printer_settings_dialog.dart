import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/data/repositories/settings_repository.dart';
import 'package:MatrixPOS/services/printing/printer_service.dart';
import 'package:flutter/material.dart';
import '../../../core/di/injection.dart';

Future<bool> showPrinterSettingsDialog(BuildContext context) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => const _PrinterSettingsDialog(),
  );

  return saved ?? false;
}

class _PrinterSettingsDialog extends StatefulWidget {
  const _PrinterSettingsDialog();

  @override
  State<_PrinterSettingsDialog> createState() => _PrinterSettingsDialogState();
}

class _PrinterSettingsDialogState extends State<_PrinterSettingsDialog> {
  final _printer = PrinterService.instance;

  late PrinterPaperSize _size = _printer.paperSize;
  late double _shift = _printer.shiftMm.clamp(-5.0, 5.0).toDouble();

  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);

    final ok = await _printer.updateSettings(
      getIt<SettingsRepository>(),
      size: _size,
      shift: _shift,
    );

    if (!mounted) return;

    if (ok) {
      Navigator.pop(context, true);
      return;
    }

    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(AppStrings.settingsSaveFailed),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Row(
          children: [
            Icon(Icons.print_rounded),
            SizedBox(width: 10),
            Text(AppStrings.settingsPrinter),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                AppStrings.settingsPaperSize,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<PrinterPaperSize>(
                initialValue: _size,
                isExpanded: true,
                items: const [
                  DropdownMenuItem(
                    value: PrinterPaperSize.mm58,
                    child: Text(AppStrings.paperSize58),
                  ),
                  DropdownMenuItem(
                    value: PrinterPaperSize.mm72,
                    child: Text(AppStrings.paperSize72),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _size = value);
                },
              ),
              const SizedBox(height: 24),
              const Text(
                AppStrings.settingsAlignment,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                _shift == 0
                    ? AppStrings.settingsNoShift
                    : '${_shift.toStringAsFixed(1)} mm',
              ),
              Slider(
                value: _shift,
                min: -5,
                max: 5,
                divisions: 20,
                activeColor: AppColors.primary,
                label: '${_shift.toStringAsFixed(1)} mm',
                onChanged: (v) => setState(() => _shift = v),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(AppStrings.settingsLeft),
                  Text(AppStrings.settingsCenter),
                  Text(AppStrings.settingsRight),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.warning),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        AppStrings.settingsPaperNote,
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text(AppStrings.settingsSaveSettings),
          ),
        ],
      ),
    );
  }
}
