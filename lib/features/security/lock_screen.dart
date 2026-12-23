import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_error_view.dart';
import '../../core/widgets/app_icon_badge.dart';
import 'security_strings.dart';
import 'stats_lock_service.dart';
import '../../core/di/injection.dart';

class LockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const LockScreen({super.key, required this.onUnlocked});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  final _pinFocus = FocusNode();

  bool? _hasPin;
  bool _failed = false;
  bool _busy = false;
  String? _error;

  StatsLockService get _service => getIt<StatsLockService>();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    _pinFocus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final hasPin = await _service.hasPin();
    if (!mounted) return;
    setState(() {
      _hasPin = hasPin;
      _failed = hasPin == null;
    });
  }

  Future<void> _submit() async {
    if (_busy || _hasPin == null) return;
    _busy = true;

    final error = _hasPin! ? await _open() : await _create();

    if (!mounted) return;
    if (error == null) {
      widget.onUnlocked();
      return;
    }

    _busy = false;
    setState(() => _error = error);
    _pin.clear();
    _confirm.clear();
    _pinFocus.requestFocus();
  }

  Future<String?> _open() async => await _service.canOpenApp(_pin.text)
      ? null
      : SecurityStrings.wrongPin;

  Future<String?> _create() async {
    if (_pin.text.length < 4) return SecurityStrings.invalidPin;
    if (_pin.text != _confirm.text) return SecurityStrings.mismatch;

    final result = await _service.save(_pin.text);
    return result.isSuccess ? null : AppStrings.settingsSaveFailed;
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    FocusNode? focusNode,
    bool autofocus = false,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      obscureText: true,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      maxLength: 8,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, counterText: ''),
      onSubmitted: (_) => _submit(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: _buildContent(),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_failed) {
      return AppErrorView(
        message: AppStrings.settingsLoadFailed,
        onRetry: () {
          setState(() => _failed = false);
          _load();
        },
      );
    }

    final hasPin = _hasPin;
    if (hasPin == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return AppCard(
      padding: const EdgeInsets.all(32),
      withShadow: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AppIconBadge(
              icon: Icons.storefront_rounded,
              size: 72,
              iconSize: 38,
              background: AppColors.primary.withValues(alpha: 0.10),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            SecurityStrings.welcome,
            textAlign: TextAlign.center,
            style: AppTextStyles.pageTitle,
          ),
          const SizedBox(height: 6),
          Text(
            hasPin ? SecurityStrings.enterToOpen : SecurityStrings.createFirst,
            textAlign: TextAlign.center,
            style: AppTextStyles.subtitle,
          ),
          const SizedBox(height: 24),
          _field(
            _pin,
            SecurityStrings.pin,
            focusNode: _pinFocus,
            autofocus: true,
          ),
          if (!hasPin) ...[
            const SizedBox(height: 12),
            _field(_confirm, SecurityStrings.confirmPin),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _submit,
            child: const Text(SecurityStrings.open),
          ),
        ],
      ),
    );
  }
}
