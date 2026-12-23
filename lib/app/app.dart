import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/theme/app_theme.dart';
import '../features/security/app_gate.dart';
import 'app_providers.dart';

class MatrixPOS extends StatelessWidget {
  const MatrixPOS({super.key});

  static const _locale = Locale('ar', 'EG');

  @override
  Widget build(BuildContext context) {
    return AppProviders(
      child: MaterialApp(
        title: 'MatrixPOS',
        debugShowCheckedModeBanner: false,
        locale: _locale,
        supportedLocales: const [_locale],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        home: const AppGate(),
      ),
    );
  }
}
