import 'package:flutter/services.dart';

class BidiText extends TextInputFormatter {
  static const mark = '\u200F';

  static final _arabic = RegExp(r'[\u0600-\u06FF]');
  static final _ltrEnd = RegExp(r'[0-9A-Za-z%)\].+\-]\s*$');

  static String clean(String text) => text.replaceAll(mark, '');

  static String prepare(String text) {
    final value = clean(text);
    final needsMark = _arabic.hasMatch(value) && _ltrEnd.hasMatch(value);
    return needsMark ? '$value$mark' : value;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final old = oldValue.text;

    final erasedMark = old.length >= 2 &&
        old.endsWith(mark) &&
        newValue.text == old.substring(0, old.length - 1) &&
        oldValue.selection.isCollapsed &&
        oldValue.selection.baseOffset == old.length;

    if (erasedMark) {
      final shorter = clean(old.substring(0, old.length - 2));
      return TextEditingValue(
        text: prepare(shorter),
        selection: TextSelection.collapsed(offset: shorter.length),
      );
    }

    final text = prepare(newValue.text);
    if (text == newValue.text) return newValue;

    int move(int offset) {
      if (offset < 0) return offset;
      final end = offset > newValue.text.length ? newValue.text.length : offset;
      return clean(newValue.text.substring(0, end)).length;
    }

    return TextEditingValue(
      text: text,
      selection: TextSelection(
        baseOffset: move(newValue.selection.baseOffset),
        extentOffset: move(newValue.selection.extentOffset),
      ),
    );
  }
}
