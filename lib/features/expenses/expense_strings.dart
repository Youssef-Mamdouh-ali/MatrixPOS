class ExpenseStrings {
  ExpenseStrings._();

  static const title = 'المصروفات';
  static const subtitle = 'سجل مصروفات المحل (إيجار، كهرباء، مرتبات...)';
  static const add = 'إضافة مصروف';
  static const name = 'بيان المصروف';
  static const amount = 'المبلغ';
  static const notes = 'ملاحظات (اختياري)';
  static const nameRequired = 'اكتب بيان المصروف';
  static const amountInvalid = 'اكتب مبلغ أكبر من صفر';
  static const monthTotal = 'إجمالي مصروفات الشهر';
  static const emptyTitle = 'لا توجد مصروفات';
  static const emptyMessage = 'لم يتم تسجيل أي مصروف في هذا الشهر';
  static const previousMonth = 'الشهر السابق';
  static const nextMonth = 'الشهر التالي';
  static const deleteTitle = 'حذف المصروف';
  static const loadFailed = 'تعذر تحميل المصروفات';
  static const saveFailed = 'تعذر حفظ المصروف';
  static const deleteFailed = 'تعذر حذف المصروف';

  static String deleteConfirm(String name) => 'هل تريد حذف "$name"؟';
}
