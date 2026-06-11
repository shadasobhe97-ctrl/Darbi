import 'package:darpi/core/theme/theme_cubit.dart';
import 'package:darpi/features/auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
// 📥 استيراد مكتبة البلوك (ضروري جداً عشان الـ BlocListener والـ context.read يشتغلوا)
import 'package:flutter_bloc/flutter_bloc.dart'; 
// 📦 استيراد المكتبة الجاهزة الخاصة بك للـ Navigation Bar
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

// 🔗 استيراد ملفات الثيم والخطوط الخاصة بمشروعك (عدلي المسارات حسب مجلداتك الفعلية)
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';

// 🔗 استيراد الكيوبت الخاص بتسجيل الخروج وضبط المظهر
// import '../../../../business_logic/cubit/logout_cubit.dart'; 
// import '../../../../business_logic/cubit/theme_cubit.dart';

class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  // الترتيب الجديد في الـ Index: 0 هو الرحلات، 1 هو الطلبات، 2 هو الرئيسية
  int _currentIndex = 2; 

  // رتبنا الشاشات لتتوافق تماماً مع ترتيب الأزرار الجديد
  final List<Widget> _screens = [
    const Center(child: Text("شاشة الرحلات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const Center(child: Text("شاشة الطلبات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const DriverHomeBody(), // الرئيسية في المنتصف
    const Center(child: Text("شاشة المدفوعات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    const Center(child: Text("شاشة الرسائل", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
  ];

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // إعداد ألوان الخلفيات الحيوية المتناسقة مع الـ Theme الحالي للتطبيق
    final Color backgroundColor = isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final Color barColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final Color buttonBgColor = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Directionality(
      textDirection: TextDirection.rtl, // لضمان قلب واجهة التطبيق كاملة للغة العربية
      
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: backgroundColor,
        drawer: DriverDrawer(parentContext: context),
        
        // IndexedStack يحافظ على الشاشات مفتوحة في الخلفية عند التنقل بين الأزرار
        body: IndexedStack(index: _currentIndex, children: _screens),
        
        // 📥 شريط التنقل السفلي السحري المعتمد على الباكج الجاهز مدمج بالألوان الذكية للثيم
        bottomNavigationBar: CurvedNavigationBar(
          backgroundColor: Colors.transparent,
          color: barColor, 
          buttonBackgroundColor: buttonBgColor, 
          height: 65.0, 
          index: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: [
            _buildNavItem(Icons.directions_bus_outlined, "الرحلات", 0),
            _buildNavItem(Icons.list_alt_outlined, "الطلبات", 1),
            _buildNavItem(Icons.home_outlined, "الرئيسية", 2),
            _buildNavItem(Icons.payment_outlined, "المدفوعات", 3),
            _buildNavItem(Icons.chat_bubble_outline, "الرسائل", 4),
          ],
        ),
      ),
    );
  }

  // مكوّن بناء الأزرار الذكي الخاص بك مع تلوين النصوص والرموز تلقائياً حسب المظهر (Dark/Light)
  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isSelected = _currentIndex == index;
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    // تحديد الألوان بناءً على حالة المظهر والوضع الحالي للزر
    final Color activeIconColor = Colors.white;
    final Color unselectedColor = isDarkMode ? AppColors.darkTextSecondary : Colors.grey[600]!;
    
    if (isSelected) {
      return Icon(icon, size: 26, color: activeIconColor);
    } else {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: unselectedColor),
          SizedBox(height: 2.h),
          Text(
            label,
            style: AppTextStyles.body(color: unselectedColor).copyWith(
              fontSize: 10.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }
  }
}

// 🧱 متن الصفحة الرئيسية (الهيدر المتدرج لـ 3 ألوان وبطاقات الإحصائيات والرحلة القادمة)
class DriverHomeBody extends StatelessWidget {
  const DriverHomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color surfaceColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final Color subTextColor = isDarkMode ? AppColors.darkTextSecondary : Colors.black54;
    final Color borderColor = isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;

    // 🎨 التدرج اللوني الثلاثي المتناسق المبني على ألوان الهيدر الأصلية للمشروع
    final List<Color> tripleGradient = isDarkMode
        ? [const Color(0xFF0C1325), const Color(0xFF005F73), AppColors.darkPrimaryGlow]
        : [const Color(0xFF004F63), AppColors.lightPrimary, const Color(0xFF14B8D4)];

    return LayoutBuilder(
      builder: (context, constraints) {
        final headerHeight = 310.h;
        final cardOverlap = 45.h; 

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: headerHeight,
              width: constraints.maxWidth,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: tripleGradient,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(35),
                  bottomRight: Radius.circular(35),
                ),
              ),
              padding: EdgeInsets.only(top: 35.h, left: 15.w, right: 15.w),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Builder(
                        builder: (ctx) => IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white, size: 28),
                          onPressed: () => Scaffold.of(ctx).openDrawer(),
                        ),
                      ),
                      const Icon(Icons.notifications_none, color: Colors.white, size: 26),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Container(
                        width: 52.w,
                        height: 52.h,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.w),
                        ),
                        child: ClipOval(
                          child: Container(
                            color: Colors.white,
                            child: Icon(Icons.person, color: AppColors.lightPrimary, size: 32.sp),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "صباح الخير",
                            style: AppTextStyles.body(color: Colors.white70).copyWith(fontSize: 13.sp, fontWeight: FontWeight.w400),
                          ),
                          Text(
                            "خالد المنصوري",
                            style: AppTextStyles.heading(color: Colors.white).copyWith(fontSize: 19.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatCard("342", "رحلة"),
                      _buildStatCard("18", "طفل"),
                      _buildStatCard("3", "عقد نشط"),
                    ],
                  ),
                ],
              ),
            ),
            
            // كرت الرحلة القادمة العائم
            Positioned(
              top: headerHeight - cardOverlap, 
              left: 20.w,
              right: 20.w,
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: borderColor, width: 0.8.w),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "الرحلة القادمة",
                      style: AppTextStyles.body(color: subTextColor).copyWith(fontSize: 13.sp, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 5.h),
                    Text(
                      "06:30 صباحاً",
                      style: TextStyle(
                        color: isDarkMode ? AppColors.darkPrimaryGlow : AppColors.lightPrimary, 
                        fontSize: 22.sp, 
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Tajawal'
                      ),
                    ),
                    SizedBox(height: 15.h),
                    CustomButton(
                      title: "بدء الرحلة القادمة",
                      onTap: () {
                        // بدء الرحلة
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      width: 95.w,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: const TextStyle(color: Color(0xFFE0E0E0), fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

// 🧱 السلايد بار (Sidebar / Drawer) المربوط بالـ Cubits مع الديالوج التأكيدي
class DriverDrawer extends StatelessWidget {
  final BuildContext parentContext;
  const DriverDrawer({super.key, required this.parentContext});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    final Color surfaceColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final Color textColor = isDarkMode ? AppColors.darkTextPrimary : Colors.black87;
    final Color borderColor = isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;
    final Color headerColor = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Drawer(
      backgroundColor: surfaceColor,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(top: 50.h, bottom: 20.h, left: 16.w, right: 16.w),
            color: headerColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 30.r,
                  backgroundColor: Colors.white24,
                  child: const Icon(Icons.person, size: 40, color: Colors.white),
                ),
                SizedBox(height: 12.h),
                Text(
                  "خالد المنصوري",
                  style: AppTextStyles.heading(color: Colors.white).copyWith(fontSize: 17.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 2.h),
                Text(
                  "سائق معتمد لدى داربي",
                  style: AppTextStyles.body(color: Colors.white70).copyWith(fontSize: 12.sp),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _drawerItem(Icons.person_outline, "الملف الشخصي", textColor),
                _drawerItem(Icons.description_outlined, "العقود", textColor),
                _drawerItem(Icons.star_border, "التقييمات", textColor),
                _drawerItem(Icons.warning_amber_rounded, "الاستثناءات", textColor),
                _drawerItem(Icons.notifications_none_outlined, "الإشعارات", textColor),
                _drawerItem(Icons.shield_outlined, "الطوارئ", textColor),
                
                // 🌗 زر ضبط المظهر المحدث
                ListTile(
                  leading: Icon(Icons.settings_outlined, color: textColor, size: 22.sp),
                  title: Text("ضبط المظهر", style: AppTextStyles.body(color: textColor).copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500)),
                  onTap: () {
                    Navigator.pop(context); // إغلاق الـ Drawer بسلام
                    _showThemeSelectionDialog(parentContext); // فتح الديالوج بالـ Context الصحيح للشاشة لمنع التجميد
                  },
                ),
                
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Divider(color: borderColor),
                ),
                
                // 🚪 زر تسجيل الخروج المحدث
                ListTile(
                  leading: const Icon(Icons.logout, color: Color(0xFFD32F2F)), 
                  title: Text(
                    "تسجيل الخروج",
                    style: AppTextStyles.button(color: const Color(0xFFD32F2F)).copyWith(fontSize: 15.sp, fontWeight: FontWeight.bold),
                  ),
                  onTap: () {
                    Navigator.pop(context); // إغلاق الـ Drawer بسلام
                    _showLogoutConfirmationDialog(parentContext); // فتح الديالوج بالـ Context الصحيح للشاشة لمنع التجميد
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, Color color) => ListTile(
        leading: Icon(icon, color: color, size: 22.sp),
        title: Text(title, style: AppTextStyles.body(color: color).copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500)),
        onTap: () {},
      );

  // 🛠️ ديالوج المظهر المعتمد والمصلح لمنع تجميد الواجهة
  void _showThemeSelectionDialog(BuildContext screenContext) {
    // جلب الـ Cubit من الـ context الحي للشاشة قبل فتح الديالوج
    final themeCubit = BlocProvider.of<ThemeCubit>(screenContext);

    showDialog(
      context: screenContext,
      builder: (BuildContext dialogContext) {
        return BlocProvider.value(
          value: themeCubit,
          child: BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  backgroundColor: Theme.of(context).cardColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                  title: const Row(
                    children: [
                      Icon(Icons.palette_outlined, color: AppColors.lightPrimary),
                      SizedBox(width: 8),
                      Text("اختر مظهر التطبيق"),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RadioListTile<bool>(
                        title: const Text("الوضع المضيء (Light Mode)"),
                        value: false,
                        groupValue: themeState.isDarkMode,
                        activeColor: AppColors.lightPrimary,
                        onChanged: (bool? value) {
                          if (value != null && themeState.isDarkMode == true) {
                            themeCubit.toggleTheme();
                            Navigator.pop(dialogContext); // إغلاق الديالوج فوراً لتحديث الواجهة بأمان
                          }
                        },
                      ),
                      RadioListTile<bool>(
                        title: const Text("الوضع المظلم (Dark Mode)"),
                        value: true,
                        groupValue: themeState.isDarkMode,
                        activeColor: AppColors.lightPrimary,
                        onChanged: (bool? value) {
                          if (value != null && themeState.isDarkMode == false) {
                            themeCubit.toggleTheme();
                            Navigator.pop(dialogContext); // إغلاق الديالوج فوراً لتحديث الواجهة بأمان
                          }
                        },
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text("إلغاء", style: TextStyle(color: Colors.grey)),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // 🛠️ ديالوج تسجيل الخروج المعتمد على الـ screenContext
  void _showLogoutConfirmationDialog(BuildContext screenContext) {
    // استخراج الـ NavigatorState الخاص بالتطبيق بالكامل وحفظه في متغير قبل إغلاق الديالوج أو الـ Drawer
    final rootNavigator = Navigator.of(screenContext, rootNavigator: true);

    showDialog(
      context: screenContext,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Theme.of(screenContext).cardColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
            title: const Row(
              children: [
                Icon(Icons.logout_rounded, color: Color(0xFFD32F2F)),
                SizedBox(width: 8),
                Text("تأكيد تسجيل الخروج"),
              ],
            ),
            content: const Text("هل أنت متأكد من أنك تريد تسجيل الخروج من تطبيق دربي؟"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext), // إغلاق الديالوج فقط
                child: const Text("إلغاء", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD32F2F),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
                onPressed: () {
                  // نغلق الديالوج أولاً بسلام باستخدام الـ context الخاص به
                  Navigator.pop(dialogContext); 
                  
                  // نستخدم الـ rootNavigator المحفوظ مسبقاً للانتقال لصفحة تسجيل الدخول وتصفير الـ Stack بأمان تام
                  rootNavigator.pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                },
                child: const Text("خروج", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      },
    );
  }
}