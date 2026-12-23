import 'package:flutter/material.dart';

class MinHeight extends StatelessWidget {
  final double height;
  final Widget child;

  const MinHeight({super.key, required this.height, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: SizedBox(
          height:
              constraints.maxHeight < height ? height : constraints.maxHeight,
          child: child,
        ),
      ),
    );
  }
}
