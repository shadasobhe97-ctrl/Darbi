import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _roleIdKey = 'role_id';
  static const String _userNameKey = 'user_name';
  static const String _userIdKey = 'user_id';
  static const String _statusKey = 'user_status';
  
  // 👈 المفتاح الجديد الخاص بحفظ حالة الثيم (مظلم أو مضيء)
  static const String _themeKey = 'is_dark_mode';

  // ===== دالة الحفظ الحقيقية (بيانات المستخدم) =====
  static Future<void> saveUserData({
    required String token,
    required int roleId,
    required String userName,
    required int userId,
    required String status,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setInt(_roleIdKey, roleId);
    await prefs.setString(_userNameKey, userName);
    await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_statusKey, status);
  }

  // ===== 👈 دوال الثيم الجديدة (حفظ وقراءة) =====

  // دالة حفظ الثيم: تستدعيها صاحبتك أو أنتِ لما المستخدم يضغط على زر تغيير الثيم في الإعدادات
  static Future<void> saveThemeMode(bool isDarkMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDarkMode); // حفظ قيمة True أو False
  }

  // دالة قراءة الثيم: تستخدم في الـ main.dart عند بداية تشغيل التطبيق ليعرف بأي مظهر يفتح
  static Future<bool> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    // إذا كان التطبيق يفتح لأول مرة ومفيش قيمة مخزنة، حيرجع false (الوضع المضيء هو الافتراضي)
    return prefs.getBool(_themeKey) ?? false;
  }

  // ===== دالات القراءة لبيانات المستخدم =====
  // دالة جلب الحالة
  static Future<String?> getUserStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_statusKey);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<int?> getRoleId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_roleIdKey);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  // ===== التحقق التلقائي =====
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ===== مسح البيانات عند تسجيل الخروج (تعديل آمن ومهم للتطبيق) =====
  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 💡 الإضافة المهمة: نقرأ خيار الثيم الحالي ونحفظه في متغير مؤقت قبل المسح
    final bool currentTheme = prefs.getBool(_themeKey) ?? false;
    
    // مسح كل البيانات (التوكن، الاسم، الآيدي، الحالة) لضمان الخروج الآمن
    await prefs.clear();
    
    // إعادة تخزين حالة الثيم فقط عشان التطبيق ما يضربش ويرجع لايت مودي بعد الـ Logout
    await prefs.setBool(_themeKey, currentTheme);
  }
}