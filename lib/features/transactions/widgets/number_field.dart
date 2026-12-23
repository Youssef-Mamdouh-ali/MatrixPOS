import 'package:flutter/material.dart';

class NumberField extends StatefulWidget {
  final double value;
  final bool isInteger;
  final double min;
  final String? label;

  final FocusNode returnFocus;

  final bool Function(double value) onChanged;

  const NumberField({
    super.key,
    required this.value,
    required this.returnFocus,
    required this.onChanged,
    this.isInteger = false,
    this.min = 0,
    this.label,
  });

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final _controller = TextEditingController(text: _format(widget.value));

  String _format(double value) =>
      widget.isInteger ? value.toInt().toString() : value.toStringAsFixed(2);

  @override
  void didUpdateWidget(NumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value &&
        double.tryParse(_controller.text) != widget.value) {
      _controller.text = _format(widget.value);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final number = widget.isInteger
        ? int.tryParse(text)?.toDouble()
        : double.tryParse(text);

    if (number == null || number < widget.min) return;
    if (!widget.onChanged(number)) _controller.text = _format(widget.value);
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (focused) {
        if (!focused) _controller.text = _format(widget.value);
      },
      child: TextField(
        controller: _controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.numberWithOptions(
          decimal: !widget.isInteger,
        ),
        decoration: InputDecoration(
          labelText: widget.label,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        ),
        onTap: () => _controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: _controller.text.length,
        ),
        onChanged: _onChanged,
        onSubmitted: (_) => widget.returnFocus.requestFocus(),
        onTapOutside: (_) => widget.returnFocus.requestFocus(),
      ),
    );
  }
}
