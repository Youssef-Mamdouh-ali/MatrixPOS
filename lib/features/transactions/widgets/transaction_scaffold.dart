import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/page_header.dart';

class TransactionScaffold extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final List<Widget> actions;
  final Widget items;
  final Widget summary;

  final VoidCallback onSave;

  const TransactionScaffold({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.items,
    required this.summary,
    required this.onSave,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.f9, includeRepeats: false):
            onSave,
      },
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageHeader(
                icon: icon,
                title: title,
                subtitle: subtitle,
                actions: actions,
              ),
              const SizedBox(height: 16),
              Expanded(child: LayoutBuilder(builder: _buildBody)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;

    if (width >= 820) {
      final summaryWidth = (width * 0.34).clamp(320.0, 440.0).toDouble();

      return SingleChildScrollView(
        child: SizedBox(
          height: height < 380 ? 380 : height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: items),
              const SizedBox(width: 16),
              SizedBox(width: summaryWidth, child: summary),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: height < 640 ? 360 : height * 0.55, child: items),
          const SizedBox(height: 16),
          SizedBox(height: height < 850 ? 380 : height * 0.45, child: summary),
        ],
      ),
    );
  }
}
