class StatsStrings {
  StatsStrings._();

  static const yesterday = 'أمس';
  static const week = 'آخر 7 أيام';
  static const invoicesAndAverage = 'متوسط الفاتورة';
  static const onCredit = 'آجل لم يُحصّل';
  static const allCollected = 'تم تحصيل كل المبيعات';
  static const howProfit = 'الربح اتحسب إزاي؟';
  static const sales = 'المبيعات';
  static const returns = 'ناقص: المرتجعات';
  static const netSales = 'صافي المبيعات';
  static const cost = 'ناقص: تكلفة البضاعة';
  static const grossProfit = 'إجمالي الربح';
  static const expenses = 'ناقص: المصروفات';
  static const netProfit = 'صافي الربح';
  static const topProducts = 'الأكثر مبيعًا';
  static const noSales = 'لا توجد مبيعات في الفترة';
  static const purchases = 'المشتريات';

  static String pieces(int n) => '$n قطعة';
  static String missingCost(int n) =>
      'تنبيه: $n سطر بيع من غير سعر شراء، فالربح الظاهر أعلى من الحقيقي.';
}
