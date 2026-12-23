class AppStrings {
  AppStrings._();

  static const appName = 'منظفات الأمير';
  static const currency = 'ج.م';
  static const currencyName = 'جنيه مصري';

  static const cancel = 'إلغاء';
  static const save = 'حفظ';
  static const saveChanges = 'حفظ التعديلات';
  static const add = 'إضافة';
  static const edit = 'تعديل';
  static const delete = 'حذف';
  static const close = 'إغلاق';
  static const print = 'طباعة';
  static const retry = 'إعادة المحاولة';
  static const restore = 'استعادة';
  static const clear = 'مسح';
  static const confirmDelete = 'تأكيد الحذف';

  static const total = 'الإجمالي';
  static const discount = 'الخصم';
  static const paid = 'المدفوع';
  static const remaining = 'المتبقي';
  static const change = 'الباقي';
  static const date = 'التاريخ';
  static const quantity = 'الكمية';
  static const price = 'السعر';
  static const optional = 'اختياري';
  static const required = 'مطلوب';
  static const invalidNumber = 'رقم غير صحيح';
  static const saveFailed = 'حدث خطأ أثناء الحفظ';
  static const noCategory = 'بدون قسم';
  static const barcode = 'الباركود';
  static const category = 'الفئة';
  static const product = 'المنتج';
  static const searchByNameOrBarcode = 'ابحث باسم المنتج أو الباركود...';
  static const clearSearch = 'مسح البحث';

  static String printError(Object e) => 'حدث خطأ أثناء الطباعة: $e';

  static String invoiceNumberLabel(String n) => 'رقم الفاتورة: $n';

  static String dateLabel(String d) => 'التاريخ: $d';

  static const valProductNameRequired = 'اسم المنتج مطلوب';
  static const valBarcodeRequired = 'الباركود مطلوب';
  static const valPriceNegative = 'السعر لا يمكن أن يكون سالبًا';
  static const valIntRequired = 'رقم صحيح مطلوب';
  static const valQuantityNegative = 'الكمية لا يمكن أن تكون سالبة';

  static const navOperations = 'العمليات';
  static const navManagement = 'الإدارة';
  static const navSales = 'المبيعات';
  static const navPurchases = 'المشتريات';
  static const navSalesReturns = 'مردود المبيعات';
  static const navProducts = 'المنتجات';
  static const navCategories = 'الأقسام';
  static const navInvoices = 'الفواتير';
  static const navStatistics = 'الإحصائيات';
  static const navSettings = 'الإعدادات';

  static const posCart = 'السلة';
  static const posCartEmpty = 'السلة فارغة';
  static const posCartEmptyHint = 'امسح باركود المنتج لإضافته إلى الفاتورة';
  static const posClearCart = 'مسح السلة';
  static const posScanLabel = 'امسح الباركود أو اكتب الكود';
  static const posSaleDone = 'تم إتمام البيع';
  static const posInvoiceSaved = 'تم حفظ الفاتورة بنجاح';
  static const posNewSale = 'بيع جديد';
  static const posCheckout = 'إتمام البيع';
  static const posReady = 'جاهز لإتمام عملية البيع';
  static const posSummary = 'ملخص الفاتورة';
  static const posSummaryHint = 'تفاصيل عملية البيع';
  static const posItemsCount = 'عدد الأصناف';
  static const posUnitsCount = 'عدد الوحدات';
  static const posIncrease = 'زيادة الكمية';
  static const posDecrease = 'تقليل الكمية';
  static const posRemoveItem = 'حذف المنتج';
  static const posSearchError = 'حدث خطأ أثناء البحث عن المنتج';

  static String posItemsBadge(int n) => '$n أصناف';

  static String posPerUnit(String price) => '$price للوحدة';

  static String posBarcodeNotFound(String code) =>
      'لا يوجد منتج بهذا الباركود: $code';

  static String posOutOfStock(String name) =>
      'المنتج "$name" غير متوفر بالمخزون';

  static String posExceedsStock(String name) =>
      'الكمية المطلوبة من "$name" أكبر من المتاح بالمخزون';
  static const posCheckoutFailed = 'تعذر تسجيل الفاتورة';

  static const invoicesTitle = 'سجل الفواتير';
  static const invoicesTotalSales = 'إجمالي المبيعات';
  static const invoicesEmptyTitle = 'لا توجد فواتير';
  static const invoicesEmptyMessage = 'لا توجد فواتير في الفترة المحددة';
  static const invoicesLoadFailed = 'تعذر تحميل الفواتير';
  static const filterAll = 'كل الفواتير';
  static const filterToday = 'اليوم';
  static const filterYesterday = 'أمس';
  static const filterThisWeek = 'هذا الأسبوع';
  static const filterThisMonth = 'هذا الشهر';

  static String invoicesCount(int n) => '$n فاتورة';

  static String invoiceRowTitle(String n) => 'فاتورة رقم $n';

  static String todaySales(String amount) => 'إجمالي مبيعات اليوم: $amount';

  static const productsAdd = 'إضافة منتج';
  static const productsTitle = 'إدارة المنتجات';
  static const productsSubtitle = 'إدارة المنتجات والمخزون والأسعار';
  static const productsInactiveTooltip = 'المنتجات المخفية';
  static const productsUnit = 'منتج';
  static const productsActions = 'إجراءات';
  static const productsNoMatchTitle = 'لا توجد منتجات مطابقة للبحث';
  static const productsNoMatchHint = 'جرّب البحث باسم أو باركود مختلف';
  static const productsEmptyTitle = 'لا توجد منتجات بعد';
  static const productsEmptyHint = 'ابدأ بإضافة أول منتج للمخزون';
  static const productsLoadFailed = 'حدث خطأ أثناء تحميل المنتجات';
  static const productsSearchFailed = 'حدث خطأ أثناء البحث';
  static const productsSaveFailed = 'حدث خطأ أثناء حفظ المنتج';
  static const productsDeleteFailed = 'حدث خطأ أثناء حذف المنتج';

  static const productFormEdit = 'تعديل المنتج';
  static const productFormNew = 'إضافة منتج جديد';
  static const productFormData = 'بيانات المنتج';
  static const productFormName = 'اسم المنتج';
  static const productFormChooseCategory = 'اختر الفئة';
  static const productFormNoCategories = 'لا توجد أقسام';
  static const productFormBarcodeHelper = 'امسحه بالسكانر أو اكتبه يدويًا';
  static const productFormPricesStock = 'الأسعار والمخزون';
  static const productFormSellPrice = 'سعر البيع';
  static const productFormCostPrice = 'سعر الشراء';
  static const productFormAvailableQty = 'الكمية المتاحة';
  static const productFormMinAlert = 'حد تنبيه المخزون';
  static const productFormMinAlertHelper = 'يظهر تنبيه عند الوصول له';
  static const productFormSubmitNew = 'إضافة المنتج';

  static String productDeleteConfirm(String name) =>
      'هل أنت متأكد من حذف "$name"؟';

  static const inactiveTitle = 'المنتجات المخفية';
  static const inactiveSubtitle =
      'يمكنك استعادة المنتجات المخفية وإعادتها للمخزون';
  static const inactiveEmptyTitle = 'لا توجد منتجات مخفية';
  static const inactiveEmptyHint = 'المنتجات التي تقوم بإخفائها ستظهر هنا';
  static const inactiveNoBarcode = 'بدون باركود';
  static const inactiveLoadFailed = 'حدث خطأ أثناء تحميل المنتجات المخفية';
  static const inactiveRestoreFailed = 'حدث خطأ أثناء استعادة المنتج';

  static String inactiveRestored(String name) => 'تم استعادة "$name" بنجاح';

  static String barcodeLabel(String b) => 'الباركود: $b';

  static String quantityLabel(int q) => 'الكمية: $q';

  static const categoriesAdd = 'إضافة قسم';
  static const categoriesTitle = 'إدارة الأقسام';
  static const categoriesSubtitle = 'إدارة أقسام المنتجات وتنظيم المخزون';
  static const categoriesUnit = 'قسم';
  static const categoriesTapToView = 'اضغط لعرض المنتجات';
  static const categoriesEmptyTitle = 'لا توجد أقسام بعد';
  static const categoriesEmptyHint = 'ابدأ بإضافة أول قسم للمنتجات';
  static const categoriesDeleteTitle = 'حذف القسم';
  static const categoriesLoadFailed = 'حدث خطأ أثناء تحميل الأقسام';
  static const categoriesSaveFailed = 'حدث خطأ أثناء حفظ القسم';
  static const categoriesDeleteFailed = 'حدث خطأ أثناء حذف القسم';

  static String categoriesDeleteConfirm(String name) =>
      'هل أنت متأكد من حذف قسم "$name"؟\n\n'
      'المنتجات المرتبطة بهذا القسم لن يتم حذفها، '
      'لكن سيتم إزالة القسم منها.';

  static const categoryFormEdit = 'تعديل القسم';
  static const categoryFormName = 'اسم القسم';
  static const categoryFormHint = 'مثال: منظفات أرضيات';
  static const categoryFormNameRequired = 'اكتب اسم القسم';
  static const categoryFormNameShort = 'اسم القسم قصير جدًا';
  static const categoryFormSaveEdit = 'حفظ التعديل';

  static const categoryProductsSubtitle = 'المنتجات الموجودة داخل هذا القسم';
  static const categoryProductsSearchResults = 'نتائج البحث';
  static const categoryProductsTotalQty = 'إجمالي الكمية';
  static const categoryProductsNoResults = 'لا توجد نتائج';
  static const categoryProductsEmptyTitle = 'لا توجد منتجات';
  static const categoryProductsEmptyHint =
      'هذا القسم لا يحتوي على أي منتجات بعد';

  static String categoryProductBarcode(String b) => 'باركود: $b';

  static String categoryProductPieces(int q) => '$q قطعة';

  static String categoryProductsNoMatch(String q) =>
      'لا توجد منتجات مطابقة لـ "$q"';

  static const purchasesStartSearch = 'ابدأ بالبحث عن منتج';
  static const purchasesStartSearchHint = 'اكتب اسم المنتج أو جزءًا منه للبحث';
  static const purchasesNoProducts = 'لا توجد منتجات';
  static const purchasesNoMatch = 'لم يتم العثور على منتجات مطابقة للبحث';
  static const purchasesSearchLabel = 'البحث عن منتج';
  static const purchasesSearchHint = 'اكتب اسم المنتج أو امسح الباركود...';
  static const purchasesCostPrice = 'سعر الشراء';
  static const purchasesEmptyTitle = 'الفاتورة فارغة';
  static const purchasesEmptyHint = 'اختر المنتجات لإضافتها إلى الفاتورة';
  static const purchasesDetails = 'تفاصيل فاتورة المشتريات';
  static const purchasesClearInvoice = 'مسح الفاتورة';
  static const purchasesSubtotal = 'الإجمالي قبل الخصم';
  static const purchasesSave = 'حفظ فاتورة المشتريات';
  static const purchasesSavedTitle = 'تم حفظ الفاتورة';
  static const purchasesSavedMessage = 'تم حفظ فاتورة المشتريات بنجاح';
  static const purchasesNewInvoice = 'فاتورة جديدة';

  static String purchasesStock(int q) => 'المخزون: $q';

  static String purchasesItemsCount(int n) => '$n منتجات';

  static const purchasesInvalidProduct = 'المنتج غير صالح';
  static const purchasesQtyPositive = 'الكمية يجب أن تكون أكبر من صفر';
  static const purchasesEmptyInvoice = 'لا يمكن حفظ فاتورة فارغة';
  static const purchasesDiscountNegative = 'الخصم لا يمكن أن يكون سالبًا';
  static const purchasesPaidNegative = 'المبلغ المدفوع لا يمكن أن يكون سالبًا';
  static const purchasesDiscountTooBig = 'الخصم أكبر من إجمالي الفاتورة';
  static const purchasesPaidTooBig = 'المبلغ المدفوع أكبر من إجمالي الفاتورة';
  static const purchasesSaveFailed = 'تعذر حفظ فاتورة المشتريات';

  static const returnReasons = [
    'المنتج تالف',
    'المنتج غير مناسب',
    'خطأ في البيع',
    'طلب العميل',
    'سبب آخر',
  ];
  static const returnsProductsNotLoaded = 'المنتجات لم يتم تحميلها بعد';
  static const returnsBarcodeNotFound = 'لم يتم العثور على منتج بهذا الباركود';
  static const returnsInvalidProduct = 'بيانات المنتج غير صحيحة';
  static const returnsInvalidInvoice = 'رقم الفاتورة غير صحيح';
  static const returnsSavedTitle = 'تم حفظ المرتجع';
  static const returnsSavedMessage = 'تم حفظ مردود المبيعات بنجاح';
  static const returnsNew = 'مرتجع جديد';
  static const returnsEmptyTitle = 'لا توجد منتجات';
  static const returnsEmptyHint = 'امسح باركود المنتج لإضافته إلى المرتجع';
  static const returnsBarcodeLabel = 'باركود المنتج';
  static const returnsBarcodeHint = 'امسح باركود المنتج';
  static const returnsItemsTitle = 'المنتجات المرتجعة';
  static const returnsInfo = 'معلومات المرتجع';
  static const returnsOriginalInvoice = 'رقم الفاتورة الأصلية';
  static const returnsReason = 'سبب المرتجع';
  static const returnsChooseReason = 'اختر السبب';
  static const returnsItemsCountLabel = 'عدد المنتجات';
  static const returnsTotal = 'إجمالي المرتجع';
  static const returnsSave = 'حفظ المرتجع';

  static String returnNumberLabel(String n) => 'رقم المرتجع: $n';

  static String returnsItemsCount(int n) => '$n منتجات';

  static const String returnsMinOneProduct = 'يجب إضافة منتج واحد على الأقل';
  static const String returnsSaveFailed = 'حصل خطأ أثناء حفظ المرتجع';

  static String returnsInvalidItemQty(String name) =>
      'كمية المنتج "$name" غير صحيحة';

  static const settingsSubtitle = 'إدارة إعدادات التطبيق والطباعة';
  static const settingsPrinter = 'إعدادات الطباعة';
  static const settingsPrinterHint = 'تحديد مقاس الورق وضبط محاذاة الفواتير';
  static const settingsPaperSize = 'مقاس الورق';
  static const settingsAlignment = 'محاذاة الطباعة';
  static const settingsNoShift = 'بدون إزاحة';
  static const settingsLeft = 'يسار';
  static const settingsCenter = 'منتصف';
  static const settingsRight = 'يمين';
  static const settingsPaperNote =
      'مقاس الورق الفعلي يعتمد على دعم الطابعة وإعدادات تعريفها.';
  static const settingsSaveSettings = 'حفظ الإعدادات';
  static const settingsApplied = 'تم تطبيق إعدادات الطباعة';

  static const statsTitle = 'إحصائيات المحل';
  static const statsSubtitle = 'تابع المبيعات والأرباح والمشتريات والمخزون';
  static const statsRefresh = 'تحديث الإحصائيات';
  static const statsToday = 'اليوم';
  static const statsMonth = 'الشهر الحالي';
  static const statsCustom = 'فترة مخصصة';
  static const statsPickStart = 'اختر تاريخ البداية';
  static const statsPickEnd = 'اختر تاريخ النهاية';
  static const statsNext = 'التالي';
  static const statsApplyRange = 'تطبيق الفترة';
  static const statsNoData = 'لا توجد بيانات متاحة';
  static const statsLoadFailed = 'تعذر تحميل الإحصائيات';

  static String statsDateLabel(String d) => 'التاريخ: $d';

  static String statsRange(String a, String b) => 'من $a إلى $b';

  static const statsSectionSales = 'ملخص المبيعات';
  static const statsSalesTotal = 'إجمالي المبيعات';
  static const statsNetSales = 'صافي المبيعات بعد المرتجعات';
  static const statsNetSalesHint = 'بعد خصم قيمة المرتجعات';
  static const statsCollected = 'المبالغ المحصلة';
  static const statsCollectedHint = 'حسب المبالغ المسجلة في الفواتير';
  static const statsDiscounts = 'الخصومات المسجلة';
  static const statsDiscountsHint = 'حسب بيانات الفواتير';

  static String statsInvoices(int n) => '$n فاتورة';

  static const statsSectionProfit = 'الأرباح وصافي الربح';
  static const statsProfitNote =
      'حساب الأرباح بعد مراعاة تكلفة البضاعة المباعة والمرتجعة والمصروفات.';
  static const statsNetProfit = 'صافي الربح';
  static const statsNetProfitPositive = 'الربح بعد خصم المصروفات';
  static const statsNetProfitNegative = 'صافي خسارة خلال الفترة';
  static const statsGrossProfit = 'إجمالي الربح';
  static const statsGrossProfitHint = 'قبل خصم المصروفات';
  static const statsCogs = 'تكلفة البضاعة المباعة';
  static const statsCogsHint = 'تكلفة المنتجات التي تم بيعها';
  static const statsReturnedCost = 'تكلفة البضاعة المرتجعة';
  static const statsReturnedCostHint = 'تكلفة المنتجات التي تم إرجاعها';

  static const statsSectionPurchases = 'المشتريات والمرتجعات';
  static const statsPurchasesTotal = 'إجمالي المشتريات';
  static const statsReturnsTotal = 'مردود المبيعات';
  static const statsExpenses = 'المصروفات';
  static const statsExpensesHint = 'خلال الفترة المحددة';

  static String statsPurchaseInvoices(int n) => '$n فاتورة شراء';

  static String statsReturnsCount(int n) => '$n مرتجع';

  static const statsSectionInventory = 'المخزون';
  static const statsActiveProducts = 'المنتجات النشطة';
  static const statsActiveProductsHint = 'منتج في النظام';
  static const statsLowStock = 'منتجات منخفضة المخزون';
  static const statsLowStockHint = 'عند حد التنبيه أو أقل';

  static const statsSectionChart = 'حركة المبيعات';
  static const statsChartTitle = 'صافي حركة البيع اليومية';
  static const statsChartHint = 'يعرض آخر 14 يومًا متاحًا من الفترة المحددة';
  static const statsChartEmpty = 'لا توجد مبيعات خلال الفترة المحددة';
  static const statsFooterNote =
      'صافي الربح = صافي المبيعات - صافي تكلفة البضاعة المباعة - المصروفات. '
      'يُرجى الانتباه إلى أن الفواتير والمرتجعات القديمة '
      'التي لم تُحفظ لها تكلفة قد تظهر أرباحها بصورة غير دقيقة.';

  static const pdfSalesInvoice = 'فاتورة مبيعات';
  static const pdfPurchaseInvoice = 'فاتورة مشتريات';
  static const pdfSalesReturn = 'مردود مبيعات';
  static const pdfInvoiceNumber = 'رقم الفاتورة';
  static const pdfReturnNumber = 'رقم المرتجع';
  static const pdfOriginalInvoice = 'الفاتورة الأصلية';
  static const pdfReturnReason = 'سبب المرتجع';
  static const pdfProduct = 'المنتج';
  static const pdfQuantity = 'الكمية';
  static const pdfSellPrice = 'سعر البيع';
  static const pdfCostPrice = 'سعر الشراء';
  static const pdfInvoiceTotal = 'إجمالي الفاتورة';
  static const pdfRefundTotal = 'إجمالي المبلغ المسترد';
  static const pdfThanks = 'شكراً لتعاملكم معنا';

  static String pdfDocName(String type, String number) => '$type $number';
  static const printerNotFound =
      'لم يتم العثور على طابعة. تأكد من توصيل الطابعة وتثبيت التعريف الخاص بها.';
  static const printerUnavailable =
      'لا توجد طابعة متاحة حاليًا. تحقق من حالة الطابعة.';
  static const printerSendFailed =
      'لم يتم إرسال المستند للطباعة. تحقق من الطابعة وحاول مرة أخرى.';

  static const errDatabase = 'حدث خطأ أثناء التعامل مع قاعدة البيانات';
  static const errDuplicate = 'هذه القيمة مسجلة من قبل';
  static const errNotFound = 'العنصر المطلوب غير موجود';
  static const errUnexpected = 'حدث خطأ غير متوقع';
  static const productDuplicateBarcode = 'هذا الباركود مسجل لمنتج آخر';
  static const categoryDuplicate = 'اسم القسم مسجل من قبل، اختر اسمًا آخر';
  static const productsLowStockFailed = 'تعذر تحميل تنبيهات المخزون';
  static const invoiceItemsLoadFailed = 'تعذر تحميل تفاصيل الفاتورة';
  static const todaySalesFailed = 'تعذر حساب مبيعات اليوم';
  static const purchasesLoadFailed = 'تعذر تحميل فواتير المشتريات';
  static const purchaseItemsLoadFailed = 'تعذر تحميل تفاصيل فاتورة المشتريات';
  static const todayPurchasesFailed = 'تعذر حساب مشتريات اليوم';

  static String errInsufficientStock(String name) =>
      'الكمية المطلوبة من "$name" أكبر من المتاح بالمخزون';

  static String productNotFoundOrInactive(String name) =>
      'المنتج "$name" غير موجود أو غير نشط';

  static String productNotFound(String name) => 'المنتج "$name" غير موجود';

  static const errBackup = 'فشل إنشاء النسخة الاحتياطية، لم يتم تحديث البيانات';
  static const returnsInvoiceNotFound = 'رقم الفاتورة الأصلية غير موجود';
  static const posQtyExceedsStock = 'لا يمكن زيادة الكمية عن المتاح بالمخزون';

  static String returnsNotInInvoice(String name) =>
      'المنتج "$name" غير موجود في الفاتورة الأصلية';

  static String returnsExceedsSold(String name, int available) =>
      'كمية المرتجع من "$name" أكبر من المتاح للإرجاع من هذه الفاتورة ($available)';

  static const returnsInvoiceHint = 'مثال: 20260101-123456';

  static const settingsLoadFailed = 'تعذر تحميل الإعدادات';
  static const settingsSaveFailed = 'تعذر حفظ الإعدادات';
  static const paperSize58 = '58 mm';
  static const paperSize72 = '72 mm';
}
