import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import 'security_strings.dart';
import 'stats_lock_service.dart';
import '../../core/di/injection.dart';

Future<bool> requestStatsAccess(BuildContext context) async {
  final service = getIt<StatsLockService>();
  final hasPin = await service.hasPin();

  if (!context.mounted) return false;
  if (hasPin == null) {
    _snack(context, AppStrings.settingsLoadFailed);
    return false;
  }

  return hasPin ? _verifyAdmin(context, service) : _newAdmin(context, service);
}

Future<void> changeStatsPin(BuildContext context) async {
  final service = getIt<StatsLockService>();
  final hasPin = await service.hasPin();

  if (!context.mounted) return;
  if (hasPin == null) {
    _snack(context, AppStrings.settingsLoadFailed);
    return;
  }

  if (hasPin) {
    final verified = await _verifyAdmin(context, service);
    if (!verified || !context.mounted) return;
  }

  final saved = await _newAdmin(context, service);
  if (saved && context.mounted) _snack(context, SecurityStrings.pinSaved);
}

Future<void> manageCashierPin(BuildContext context) async {
  final service = getIt<StatsLockService>();
  if (!await requestStatsAccess(context) || !context.mounted) return;

  if (await service.hasCashierPin()) {
    if (!context.mounted) return;
    final remove = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text(SecurityStrings.cashierTitle),
        content: const Text(SecurityStrings.cashierExists),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(SecurityStrings.cashierRemove),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(SecurityStrings.cashierChange),
          ),
        ],
      ),
    );
    if (remove == null || !context.mounted) return;

    if (remove) {
      final result = await service.removeCashier();
      if (context.mounted) {
        _snack(
          context,
          result.isSuccess
              ? SecurityStrings.cashierRemoved
              : AppStrings.settingsSaveFailed,
        );
      }
      return;
    }
  }

  if (!context.mounted) return;
  final saved = await _showPinDialog(
    context,
    title: SecurityStrings.cashierSet,
    needsConfirm: true,
    onSubmit: (pin) async {
      if (await service.verify(pin)) return SecurityStrings.sameAsOther;
      final result = await service.saveCashier(pin);
      return result.isSuccess ? null : AppStrings.settingsSaveFailed;
    },
  );
  if (saved && context.mounted) _snack(context, SecurityStrings.pinSaved);
}

Future<bool> _verifyAdmin(BuildContext context, StatsLockService service) =>
    _showPinDialog(
      context,
      title: SecurityStrings.enterTitle,
      needsConfirm: false,
      onSubmit: (pin) async =>
          await service.verify(pin) ? null : SecurityStrings.wrongPin,
    );

Future<bool> _newAdmin(BuildContext context, StatsLockService service) =>
    _showPinDialog(
      context,
      title: SecurityStrings.setTitle,
      needsConfirm: true,
      onSubmit: (pin) async {
        if (await service.isCashierPin(pin)) return SecurityStrings.sameAsOther;
        final result = await service.save(pin);
        return result.isSuccess ? null : AppStrings.settingsSaveFailed;
      },
    );

void _snack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));
}

typedef _PinSubmit = Future<String?> Function(String pin);

Future<bool> _showPinDialog(
  BuildContext context, {
  required String title,
  required bool needsConfirm,
  required _PinSubmit onSubmit,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (_) => _PinDialog(
      title: title,
      needsConfirm: needsConfirm,
      onSubmit: onSubmit,
    ),
  );
  return ok ?? false;
}

class _PinDialog extends StatefulWidget {
  final String title;
  final bool needsConfirm;
  final _PinSubmit onSubmit;

  const _PinDialog({
    required this.title,
    required this.needsConfirm,
    required this.onSubmit,
  });

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    _busy = true;

    final error = await _process(_pin.text);

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }

    _busy = false;
    setState(() => _error = error);
  }

  Future<String?> _process(String pin) async {
    if (widget.needsConfirm) {
      if (pin.length < 4) return SecurityStrings.invalidPin;
      if (pin != _confirm.text) return SecurityStrings.mismatch;
    }
    return widget.onSubmit(pin);
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool autofocus = false,
  }) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 8,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, counterText: ''),
      onSubmitted: (_) => _submit(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(_pin, SecurityStrings.pin, autofocus: true),
            if (widget.needsConfirm) ...[
              const SizedBox(height: 12),
              _field(_confirm, SecurityStrings.confirmPin),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: const TextStyle(color: AppColors.danger)),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text(SecurityStrings.confirm),
        ),
      ],
    );
  }
}
