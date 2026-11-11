import 'package:flutter/widgets.dart';

/// Lightweight English -> Arabic dictionary used by the localized [Text]
/// wrapper. The app ships two languages, so a generated ARB pipeline would add
/// a lot of ceremony for little benefit. Unknown strings (mostly demo data such
/// as store and product names) intentionally fall through unchanged.
class AppLocalizations {
  AppLocalizations._();

  static bool _arabic = false;

  /// Updated by the root app whenever the persisted language changes. It lets
  /// context-free helpers (for example [Validators]) return localized text.
  static void setLanguageCode(String code) => _arabic = code == 'ar';

  static String global(String text) => translate(text, arabic: _arabic);

  static String translate(String text, {required bool arabic}) {
    if (!arabic || text.isEmpty) return text;
    final exact = _ar[text];
    if (exact != null) return exact;

    var result = text;
    for (final rule in _rules) {
      final match = rule.pattern.firstMatch(result);
      if (match != null) {
        result = rule.replace(match);
        break;
      }
    }

    result = result
        .replaceAll('EGP', 'ج.م')
        .replaceAllMapped(RegExp(r'\bAM\b'), (_) => 'ص')
        .replaceAllMapped(RegExp(r'\bPM\b'), (_) => 'م');
    for (final entry in _months.entries) {
      result = result.replaceAllMapped(
          RegExp('\\b${entry.key}\\b'), (_) => entry.value);
    }
    return result;
  }

  static const _months = {
    'Jan': 'يناير',
    'Feb': 'فبراير',
    'Mar': 'مارس',
    'Apr': 'أبريل',
    'May': 'مايو',
    'Jun': 'يونيو',
    'Jul': 'يوليو',
    'Aug': 'أغسطس',
    'Sep': 'سبتمبر',
    'Oct': 'أكتوبر',
    'Nov': 'نوفمبر',
    'Dec': 'ديسمبر',
  };

  static final List<_TranslationRule> _rules = [
    _TranslationRule(RegExp(r'^(\d{1,2}) ([A-Z][a-z]{2}) (\d{4}), (.+)$'),
        (m) => '${m[1]} ${_months[m[2]] ?? m[2]} ${m[3]}، ${m[4]}'),
    _TranslationRule(
        RegExp(r'^(Good morning|Good afternoon|Good evening), (.+)$'),
        (m) => '${_greeting(m[1]!)}, ${m[2]}'),
    _TranslationRule(
        RegExp(r'^Delivering to (.+)$'), (m) => 'التوصيل إلى ${m[1]}'),
    _TranslationRule(
        RegExp(r'^Ordering from (.+)$'), (m) => 'الطلب من ${m[1]}'),
    _TranslationRule(RegExp(r'^Order (SD-[\w-]+) from (.+)$'),
        (m) => 'الطلب ${m[1]} من ${m[2]}'),
    _TranslationRule(RegExp(r'^Order (SD-[\w-]+)$'), (m) => 'الطلب ${m[1]}'),
    _TranslationRule(RegExp(r'^Track (.+)$'), (m) => 'تتبع ${m[1]}'),
    _TranslationRule(RegExp(r'^Placed (.+)$'), (m) => 'تم الطلب ${m[1]}'),
    _TranslationRule(RegExp(r'^Search in (.+)$'), (m) => 'ابحث في ${m[1]}'),
    _TranslationRule(RegExp(r'^Resend code in (\d+)s$'),
        (m) => 'إعادة إرسال الرمز خلال ${m[1]} ث'),
    _TranslationRule(RegExp(r'^We sent a 6-digit code to (.+)\.$'),
        (m) => 'أرسلنا رمزًا مكوّنًا من 6 أرقام إلى ${m[1]}.'),
    _TranslationRule(RegExp(r'^Demo mode: use code (.+)\.$'),
        (m) => 'الوضع التجريبي: استخدم الرمز ${m[1]}.'),
    _TranslationRule(RegExp(r'^Demo account: (.+) / (.+)$'),
        (m) => 'حساب تجريبي: ${m[1]} / ${m[2]}'),
    _TranslationRule(
        RegExp(r'^Live API: (.+)$'), (m) => 'واجهة مباشرة: ${m[1]}'),
    _TranslationRule(
        RegExp(r'^(\d+)-(\d+) min$'), (m) => '${m[1]}–${m[2]} دقيقة'),
    _TranslationRule(
        RegExp(r'^Min EGP ([\d.]+)$'), (m) => 'الحد الأدنى ج.م ${m[1]}'),
    _TranslationRule(
        RegExp(r'^EGP ([\d.]+) each$'), (m) => 'ج.م ${m[1]} للقطعة'),
    _TranslationRule(
        RegExp(r'^EGP ([\d.]+) delivery$'), (m) => 'توصيل ج.م ${m[1]}'),
    _TranslationRule(RegExp(r'^Only (\d+) left$'), (m) => 'متبقي ${m[1]} فقط'),
    _TranslationRule(RegExp(r'^Only (\d+) of (.+) available\.$'),
        (m) => 'متاح ${m[1]} فقط من ${m[2]}.'),
    _TranslationRule(RegExp(r'^([\d.]+) km$'), (m) => '${m[1]} كم'),
    _TranslationRule(RegExp(r'^Arriving in about (\d+) min$'),
        (m) => 'الوصول خلال حوالي ${m[1]} دقيقة'),
    _TranslationRule(
        RegExp(r'^Last updated (.+)$'), (m) => 'آخر تحديث ${m[1]}'),
    _TranslationRule(
        RegExp(
            r'^Add EGP ([\d.]+) more to reach the minimum order of EGP ([\d.]+)\.$'),
        (m) => 'أضف ج.م ${m[1]} للوصول إلى الحد الأدنى للطلب ج.م ${m[2]}.'),
    _TranslationRule(RegExp(r'^(.+) removed from cart\.$'),
        (m) => 'تمت إزالة ${m[1]} من السلة.'),
    _TranslationRule(RegExp(r'^(\d+) items?$'), (m) => '${m[1]} عنصر'),
    _TranslationRule(RegExp(r'^View cart · (\d+) items?$'),
        (m) => 'عرض السلة · ${m[1]} عنصر'),
    _TranslationRule(
        RegExp(r'^Checkout · (.+)$'), (m) => 'إتمام الطلب · ${m[1]}'),
    _TranslationRule(
        RegExp(r'^Add to cart · (.+)$'), (m) => 'أضف إلى السلة · ${m[1]}'),
    _TranslationRule(RegExp(r'^Sold by (.+)$'), (m) => 'يُباع بواسطة ${m[1]}'),
    _TranslationRule(
        RegExp(r'^Add (.+) to cart$'), (m) => 'أضف ${m[1]} إلى السلة'),
    _TranslationRule(
        RegExp(r'^(.+) is closed right now\.$'), (m) => '${m[1]} مغلق الآن.'),
    _TranslationRule(
        RegExp(
            r'^Your cart has items from (.+)\. Adding from (.+) will clear it\.$'),
        (m) => 'سلتك تحتوي على عناصر من ${m[1]}. الإضافة من ${m[2]} ستمسحها.'),
    _TranslationRule(
        RegExp(r'^Starting a new cart will remove the items from (.+)\.$'),
        (m) => 'بدء سلة جديدة سيزيل العناصر من ${m[1]}.'),
    _TranslationRule(
        RegExp(r'^Connection lost\. (.+)$'), (m) => 'انقطع الاتصال. ${m[1]}'),
    _TranslationRule(RegExp(r'^(.+) is required$'), (m) => '${m[1]} مطلوب'),
    _TranslationRule(RegExp(r'^(\d+) min ago$'), (m) => 'منذ ${m[1]} دقيقة'),
    _TranslationRule(RegExp(r'^(\d+) h ago$'), (m) => 'منذ ${m[1]} ساعة'),
  ];

  static String _greeting(String english) => switch (english) {
        'Good morning' => 'صباح الخير',
        'Good afternoon' => 'مساء الخير',
        _ => 'مساء الخير',
      };

  static const _ar = <String, String>{
    // Shared / errors.
    'Something went wrong': 'حدث خطأ ما',
    'Something went wrong. Please try again.':
        'حدث خطأ ما. يُرجى المحاولة مرة أخرى.',
    'Try again': 'إعادة المحاولة',
    'Cancel': 'إلغاء',
    'Confirm': 'تأكيد',
    'Clear': 'مسح',
    'Reset': 'إعادة تعيين',
    'Save changes': 'حفظ التغييرات',
    'Save settings': 'حفظ الإعدادات',
    'Saving…': 'جارٍ الحفظ…',
    'Settings saved.': 'تم حفظ الإعدادات.',
    'You have unsaved changes.': 'لديك تغييرات غير محفوظة.',
    'Preferences are saved on this device.': 'تم حفظ التفضيلات على هذا الجهاز.',
    'Settings': 'الإعدادات',
    'Appearance': 'المظهر',
    'Night mode': 'الوضع الليلي',
    'Dark colours across the app': 'ألوان داكنة في جميع أنحاء التطبيق',
    'Language': 'اللغة',
    'English': 'English',
    'العربية': 'العربية',
    'Notifications': 'الإشعارات',
    'Order notifications': 'إشعارات الطلبات',
    'Get status updates for your deliveries.':
        'احصل على تحديثات حالة توصيلاتك.',
    'Promotional offers': 'العروض الترويجية',
    'Deals and recommendations from SwiftDrop.': 'عروض وتوصيات من SwiftDrop.',
    'Send test notification': 'إرسال إشعار تجريبي',
    'Shows a sample alert in the notification center.':
        'يعرض تنبيهًا تجريبيًا في مركز الإشعارات.',
    'Test notification sent.': 'تم إرسال الإشعار التجريبي.',
    'Test notification': 'إشعار تجريبي',
    'This is a sample notification from SwiftDrop.':
        'هذا إشعار تجريبي من SwiftDrop.',
    'Mark all as read': 'تعليم الكل كمقروء',
    'Data source': 'مصدر البيانات',
    'Demo mode: local sample data, no network':
        'الوضع التجريبي: بيانات محلية، دون اتصال بالشبكة',
    'Version 0.2.0': 'الإصدار 0.2.0',
    'Reset demo data?': 'إعادة تعيين بيانات العرض؟',
    'Reset demo data': 'إعادة تعيين بيانات العرض',
    'Orders, cart, accounts, profile edits and saved settings return to the starting state, and you will be logged out.':
        'ستعاد الطلبات والسلة والحسابات وتعديلات الملف الشخصي والإعدادات المحفوظة إلى الحالة الأولية، وسيتم تسجيل خروجك.',
    'Profile': 'الملف الشخصي',
    'Loading profile…': 'جارٍ تحميل الملف الشخصي…',
    'No phone number yet': 'لا يوجد رقم هاتف بعد',
    'Edit profile': 'تعديل الملف الشخصي',
    'Order history': 'سجل الطلبات',
    'Log out?': 'تسجيل الخروج؟',
    'You will need to log in again to place orders.':
        'ستحتاج إلى تسجيل الدخول مجددًا لإجراء الطلبات.',
    'Log out': 'تسجيل الخروج',
    'Demo account': 'حساب تجريبي',
    'Profile updated.': 'تم تحديث الملف الشخصي.',
    'Add photo': 'إضافة صورة',
    'Change photo': 'تغيير الصورة',
    'Full name': 'الاسم الكامل',
    'Phone number': 'رقم الهاتف',
    'Street address': 'عنوان الشارع',
    'Building / apt': 'المبنى / الشقة',
    'City': 'المدينة',
    'Profile photo': 'صورة الملف الشخصي',
    'Choose from gallery': 'اختيار من المعرض',
    'Take a photo': 'التقاط صورة',
    'Remove photo': 'إزالة الصورة',
    'Your photo is saved on this device.': 'تُحفظ صورتك على هذا الجهاز.',
    'Profile photo removed.': 'تمت إزالة صورة الملف الشخصي.',
    'Profile photo updated.': 'تم تحديث صورة الملف الشخصي.',
    'Change profile photo': 'تغيير صورة الملف الشخصي',

    // Notifications center.
    'No notifications yet': 'لا توجد إشعارات بعد',
    'Order updates and offers will show up here.':
        'ستظهر تحديثات الطلبات والعروض هنا.',
    'Clear all': 'مسح الكل',
    'Clear notifications?': 'مسح الإشعارات؟',
    'All notifications will be removed.': 'ستتم إزالة جميع الإشعارات.',
    'Welcome to SwiftDrop': 'مرحبًا بك في SwiftDrop',
    'Your orders, offers and delivery updates will appear here.':
        'ستظهر طلباتك وعروضك وتحديثات التوصيل هنا.',
    'Just now': 'الآن',
    'Notification': 'إشعار',
    'Notifications center': 'مركز الإشعارات',

    // Navigation and home.
    'Home': 'الرئيسية',
    'Stores': 'المتاجر',
    'Cart': 'السلة',
    'Orders': 'الطلبات',
    'Good morning': 'صباح الخير',
    'Good afternoon': 'مساء الخير',
    'Good evening': 'مساء الخير',
    'Delivering to your address': 'التوصيل إلى عنوانك',
    'Search stores or products': 'ابحث عن متاجر أو منتجات',
    'Categories': 'الفئات',
    'Could not load categories. Tap to retry':
        'تعذّر تحميل الفئات. اضغط لإعادة المحاولة',
    'Loading stores…': 'جارٍ تحميل المتاجر…',
    'No stores available yet': 'لا توجد متاجر متاحة بعد',
    'Featured stores': 'متاجر مميزة',
    'See all': 'عرض الكل',
    'Near you': 'بالقرب منك',

    // Authentication.
    'Welcome back': 'مرحبًا بعودتك',
    'Sign in to order from stores near you.':
        'سجّل الدخول للطلب من المتاجر القريبة منك.',
    'Email': 'البريد الإلكتروني',
    'Password': 'كلمة المرور',
    'Show password': 'إظهار كلمة المرور',
    'Hide password': 'إخفاء كلمة المرور',
    'Log in': 'تسجيل الدخول',
    'Continue as Demo User': 'المتابعة كمستخدم تجريبي',
    'Continue with Gmail': 'المتابعة باستخدام Gmail',
    "Don't have an account?": 'ليس لديك حساب؟',
    'Sign up': 'إنشاء حساب',
    'Create account': 'إنشاء حساب',
    'At least 8 characters': '8 أحرف على الأقل',
    'Confirm password': 'تأكيد كلمة المرور',
    'Verify your email': 'تحقق من بريدك الإلكتروني',
    'Verification code': 'رمز التحقق',
    'Verify': 'تحقق',
    'Resend code': 'إعادة إرسال الرمز',
    'A new code was sent.': 'تم إرسال رمز جديد.',
    'Email verified. You can log in now.':
        'تم التحقق من البريد الإلكتروني. يمكنك تسجيل الدخول الآن.',

    // Onboarding and splash.
    'Skip': 'تخطي',
    'Everything nearby, delivered fast': 'كل ما تحتاجه قريبًا، ويصلك بسرعة',
    'Groceries, meals, pharmacy items and more from stores around you.':
        'بقالة ووجبات ومستلزمات صيدلية والمزيد من المتاجر حولك.',
    'Follow your order live': 'تابع طلبك مباشرة',
    'See each step of your order and your courier on the map.':
        'شاهد كل خطوة في طلبك وموقع المندوب على الخريطة.',
    'Simple, flexible checkout': 'دفع بسيط ومرن',
    'Choose your address and payment method in a few taps.':
        'اختر عنوانك وطريقة الدفع ببضع نقرات.',
    'Get started': 'ابدأ الآن',
    'Next': 'التالي',
    'Hyper-local delivery, in minutes': 'توصيل محلي فائق السرعة، في دقائق',
    'SwiftDrop, hyper-local delivery': 'SwiftDrop، توصيل محلي فائق السرعة',

    // Cart.
    'Your cart is empty': 'سلتك فارغة',
    'Browse stores and add something you like.': 'تصفّح المتاجر وأضف ما يعجبك.',
    'Browse stores': 'تصفّح المتاجر',
    'Subtotal': 'المجموع الفرعي',
    'Delivery fee': 'رسوم التوصيل',
    'Total': 'الإجمالي',
    'Prices and stock are confirmed again when you place the order.':
        'تُؤكّد الأسعار والمخزون مرة أخرى عند إتمام الطلب.',
    'Clear cart?': 'مسح السلة؟',
    'All items will be removed from your cart.':
        'ستتم إزالة جميع العناصر من سلتك.',
    'Remove': 'إزالة',
    'View cart': 'عرض السلة',
    'item': 'عنصر',
    'items': 'عناصر',

    // Stores and products.
    'Clear search': 'مسح البحث',
    'All': 'الكل',
    'Finding stores…': 'جارٍ البحث عن المتاجر…',
    'No stores found': 'لم يتم العثور على متاجر',
    'Try a different search or category.': 'جرّب بحثًا أو فئة مختلفة.',
    'Clear filters': 'مسح عوامل التصفية',
    'Store': 'متجر',
    'Loading store…': 'جارٍ تحميل المتجر…',
    'Closed right now. You can browse, but ordering is unavailable.':
        'مغلق الآن. يمكنك التصفح، لكن الطلب غير متاح.',
    'Loading products…': 'جارٍ تحميل المنتجات…',
    'No products found': 'لم يتم العثور على منتجات',
    'Try a different search.': 'جرّب بحثًا مختلفًا.',
    'Free delivery': 'توصيل مجاني',
    'In stock': 'متوفر',
    'Out of stock': 'غير متوفر',
    'Sold out': 'نفدت الكمية',
    'Store is closed': 'المتجر مغلق',
    'Closed': 'مغلق',
    'Add to cart': 'أضف إلى السلة',

    // Orders.
    'My orders': 'طلباتي',
    'Loading your orders…': 'جارٍ تحميل طلباتك…',
    'No orders yet': 'لا توجد طلبات بعد',
    'When you place an order it will show up here.':
        'عند إجراء طلب، سيظهر هنا.',
    'Active': 'النشطة',
    'Past orders': 'الطلبات السابقة',
    'Track order': 'تتبع الطلب',
    'Loading order…': 'جارٍ تحميل الطلب…',
    'Cancel this order?': 'إلغاء هذا الطلب؟',
    'This cannot be undone.': 'لا يمكن التراجع عن هذا الإجراء.',
    'Cancel order': 'إلغاء الطلب',
    'Order cancelled.': 'تم إلغاء الطلب.',
    'Order status': 'حالة الطلب',
    'Your courier': 'المندوب',
    'Items': 'العناصر',
    'Delivery & payment': 'التوصيل والدفع',
    'Simulated payment. Nothing was charged.': 'دفع محاكى. لم يتم خصم أي مبلغ.',
    'Pending': 'قيد الانتظار',
    'Order placed': 'تم تقديم الطلب',
    'Confirmed': 'مؤكد',
    'Preparing': 'قيد التحضير',
    'On the way': 'في الطريق',
    'Delivered': 'تم التوصيل',
    'Cancelled': 'ملغي',
    'Cash on Delivery': 'الدفع عند الاستلام',
    'Pay the courier in cash when your order arrives':
        'ادفع للمندوب نقدًا عند وصول طلبك',
    'Card (demo)': 'بطاقة (تجريبي)',
    'Simulated card payment. Nothing is charged':
        'دفع بطاقة محاكى. لن يتم خصم أي مبلغ',
    'Wallet (demo)': 'محفظة (تجريبي)',
    'Simulated wallet payment. Nothing is charged':
        'دفع محفظة محاكى. لن يتم خصم أي مبلغ',

    // Checkout and confirmation.
    'Checkout': 'إتمام الطلب',
    'Place demo order': 'تقديم طلب تجريبي',
    'Place order': 'تقديم الطلب',
    'Delivery details': 'تفاصيل التوصيل',
    'Payment method': 'طريقة الدفع',
    'Order summary': 'ملخص الطلب',
    'The final total is confirmed when the order is placed.':
        'يُؤكّد الإجمالي النهائي عند تقديم الطلب.',
    'Notes for the courier (optional)': 'ملاحظات للمندوب (اختياري)',
    'Confirming your order…': 'جارٍ تأكيد طلبك…',
    'Order placed!': 'تم تقديم الطلب!',
    'Payment': 'الدفع',
    'Deliver to': 'التوصيل إلى',
    'This is a simulated order. No real payment, store or courier is involved.':
        'هذا طلب محاكى. لا يتضمن دفعًا حقيقيًا أو متجرًا أو مندوبًا فعليًا.',
    'View order details': 'عرض تفاصيل الطلب',
    'Back to home': 'العودة إلى الرئيسية',

    // Tracking.
    'Connecting to live tracking…': 'جارٍ الاتصال بالتتبع المباشر…',
    'Order received': 'تم استلام الطلب',
    'The store confirmed your order': 'أكّد المتجر طلبك',
    'Your order is being prepared': 'جارٍ تحضير طلبك',
    'Your courier is on the way': 'المندوب في الطريق إليك',
    'Delivered. Enjoy!': 'تم التوصيل. بالهناء والشفاء!',
    'Order cancelled': 'تم إلغاء الطلب',
    'Simulated': 'محاكى',
    'Progress': 'التقدم',
    'Demo feature: tracking is simulated locally. No real courier or location data is used.':
        'ميزة تجريبية: التتبع محاكى محليًا. لا يتم استخدام مندوب أو بيانات موقع حقيقية.',
    'Back to order history': 'العودة إلى سجل الطلبات',

    // Demo and shared widgets.
    'Demo mode: sample data only. No real orders, payments or couriers.':
        'الوضع التجريبي: بيانات تجريبية فقط. لا طلبات أو مدفوعات أو مندوبون حقيقيون.',
    'Decrease quantity': 'تقليل الكمية',
    'Increase quantity': 'زيادة الكمية',
    'Order confirmed': 'تم تأكيد الطلب',
    'Simulated map showing the store, the courier and your address':
        'خريطة محاكاة تعرض المتجر والمندوب وعنوانك',

    // Validation and image-picker errors.
    'Email is required': 'البريد الإلكتروني مطلوب',
    'Enter a valid email': 'أدخل بريدًا إلكترونيًا صالحًا',
    'Password is required': 'كلمة المرور مطلوبة',
    'Please confirm your password': 'يُرجى تأكيد كلمة المرور',
    'Passwords do not match': 'كلمتا المرور غير متطابقتين',
    'This field': 'هذا الحقل',
    'Full name is required': 'الاسم الكامل مطلوب',
    'Enter your full name': 'أدخل اسمك الكامل',
    'Phone number is required': 'رقم الهاتف مطلوب',
    'Use digits only': 'استخدم الأرقام فقط',
    'Enter a valid phone number': 'أدخل رقم هاتف صالحًا',
    'Enter the 6-digit code': 'أدخل الرمز المكوّن من 6 أرقام',
    'Code must be 6 digits': 'يجب أن يتكون الرمز من 6 أرقام',
    'That image could not be read. Try another one.':
        'تعذّرت قراءة هذه الصورة. جرّب صورة أخرى.',
    'Please choose an image smaller than 5 MB.':
        'يُرجى اختيار صورة أصغر من 5 ميجابايت.',

    // Demo catalogue categories, product sections and common labels.
    'Groceries': 'البقالة',
    'Restaurants': 'المطاعم',
    'Pharmacy': 'الصيدلية',
    'Bakery': 'المخبز',
    'Coffee': 'القهوة',
    'Produce': 'الخضروات والفواكه',
    'Dairy': 'منتجات الألبان',
    'Pantry': 'البقالة الجافة',
    'Burgers': 'البرجر',
    'Sides': 'الأطباق الجانبية',
    'Drinks': 'المشروبات',
    'Wellness': 'العناية الصحية',
    'Personal care': 'العناية الشخصية',
    'First aid': 'الإسعافات الأولية',
    'Pastries': 'المعجنات',
    'Bread': 'الخبز',
    'Sweet': 'الحلويات',
    'Hot': 'ساخن',
    'Cold': 'بارد',
    'Snacks': 'الوجبات الخفيفة',

    // Demo data people and stores (kept recognizable but translated).
    'Motorbike': 'دراجة نارية',
    'Omar Hassan': 'عمر حسن',
    'Fresh Basket Market': 'سوق السلة الطازجة',
    'Burger Lab': 'مختبر البرجر',
    'CityCare Pharmacy': 'صيدلية سيتي كير',
    'Golden Crust Bakery': 'مخبز القشرة الذهبية',
    'Bean & Brew': 'بين آند برو',
    'Green Corner Grocer': 'بقالة الركن الأخضر',
    'Everyday groceries and fresh produce': 'بقالة يومية ومنتجات طازجة',
    'Smash burgers and loaded fries': 'برجر سماش وبطاطس محملة',
    'Health essentials and personal care': 'مستلزمات صحية وعناية شخصية',
    'Fresh bread and pastries every morning': 'خبز طازج ومعجنات كل صباح',
    'Specialty coffee and cold brew': 'قهوة مختصة وكولد برو',
    'Organic fruit, veg and pantry staples':
        'فواكه وخضروات عضوية ومستلزمات أساسية',
    'Demo Customer': 'عميل تجريبي',
    'Alexandria': 'الإسكندرية',
    '25 Corniche Road': '25 طريق الكورنيش',
    'Apt 4B': 'شقة 4ب',
  };
}

class _TranslationRule {
  const _TranslationRule(this.pattern, this.replace);

  final RegExp pattern;
  final String Function(Match match) replace;
}

extension AppLocalizationContext on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  String tr(String text) => AppLocalizations.translate(text, arabic: isArabic);
}
