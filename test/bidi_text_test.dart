import 'package:MatrixPOS/core/utils/bidi_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

TextEditingValue _value(String text, [int? offset]) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset ?? text.length),
    );

void main() {
  const mark = BidiText.mark;
  final formatter = BidiText();

  test('اسم عربي آخره رقم بياخد علامة وبتتشال قبل الحفظ', () {
    expect(BidiText.prepare('كلور 5'), 'كلور 5$mark');
    expect(BidiText.clean('كلور 5$mark'), 'كلور 5');
    expect(BidiText.prepare('كلور'), 'كلور');
    expect(BidiText.prepare('Pril 5'), 'Pril 5');
  });

  test('الكتابة بعد العلامة بتيجي في آخر الاسم', () {
    final result = formatter.formatEditUpdate(
      _value('كلور 5$mark'),
      _value('كلور 5$mark '),
    );
    expect(BidiText.clean(result.text), 'كلور 5 ');
  });

  test('Backspace في الآخر بيمسح الرقم مش العلامة', () {
    final result = formatter.formatEditUpdate(
      _value('كلور 5$mark'),
      _value('كلور 5'),
    );
    expect(result.text, 'كلور ');
    expect(result.selection.baseOffset, 5);
  });
}
