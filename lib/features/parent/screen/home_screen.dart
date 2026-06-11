import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:darpi/core/theme/app_colors.dart';
import 'package:darpi/core/theme/text_styles.dart';
import 'package:darpi/core/theme/theme_cubit.dart';
import 'package:darpi/features/auth/screens/login_screen.dart';
import 'package:darpi/core/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ParentHomeScreen extends StatefulWidget {
  const ParentHomeScreen({super.key});

  @override
  State<ParentHomeScreen> createState() => _ParentHomeScreenState();
}

class _ParentHomeScreenState extends State<ParentHomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 2;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const Center(child: Text("الرحلات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      const Center(child: Text("الأطفال", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      _ParentHomeBody(onMenuTap: () => _scaffoldKey.currentState?.openDrawer()),
      const Center(child: Text("المدفوعات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
      const Center(child: Text("الرسائل", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor = isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final Color barColor = isDarkMode ? AppColors.darkCard : Colors.white;
    final Color btnColor = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: bgColor,
        drawer: _ParentDrawer(scaffoldContext: context),
        body: IndexedStack(index: _currentIndex, children: _screens),
        bottomNavigationBar: CurvedNavigationBar(
          backgroundColor: Colors.transparent,
          color: barColor,
          buttonBackgroundColor: btnColor,
          height: 62,
          index: _currentIndex,
          animationDuration: const Duration(milliseconds: 300),
          onTap: (i) => setState(() => _currentIndex = i),
          items: [
            _navIcon(Icons.directions_bus_outlined, "الرحلات", 0),
            _navIcon(Icons.child_care_rounded, "الأطفال", 1),
            _navIcon(Icons.home_rounded, "الرئيسية", 2),
            _navIcon(Icons.account_balance_wallet_outlined, "المدفوعات", 3),
            _navIcon(Icons.chat_bubble_outline_rounded, "الرسائل", 4),
          ],
        ),
      ),
    );
  }

  Widget _navIcon(IconData icon, String label, int index) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bool isSelected = _currentIndex == index;
    final Color unsel = isDarkMode ? AppColors.darkTextSecondary : Colors.grey[600]!;

    if (isSelected) return Icon(icon, size: 26, color: Colors.white);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 22, color: unsel),
        SizedBox(height: 2.h),
        Text(label, style: TextStyle(fontSize: 9.sp, color: unsel, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// 🏠 جسم الصفحة الرئيسية لولي الأمر
// ─────────────────────────────────────────────
class _ParentHomeBody extends StatelessWidget {
  final VoidCallback onMenuTap;
  const _ParentHomeBody({required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color surface = isDarkMode ? AppColors.darkCard : Colors.white;
    final Color subText = isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final Color border = isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;
    final Color primary = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;

    final List<Color> gradient = isDarkMode
        ? [const Color(0xFF0C1325), const Color(0xFF005F73), AppColors.darkPrimaryGlow]
        : [const Color(0xFF004F63), AppColors.lightPrimary, const Color(0xFF14B8D4)];

    return LayoutBuilder(builder: (context, constraints) {
      const headerH = 290.0;
      const cardOverlap = 48.0;

      return Stack(clipBehavior: Clip.none, children: [
        // ── Header ──
        Container(
          height: headerH,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradient,
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(36),
              bottomRight: Radius.circular(36),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // AppBar Row
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  IconButton(
                    icon: const Icon(Icons.menu_rounded, color: Colors.white, size: 28),
                    onPressed: onMenuTap,
                  ),
                  Row(children: [
                    Stack(children: [
                      const Icon(Icons.notifications_outlined, color: Colors.white, size: 26),
                      Positioned(
                        top: 0, left: 0,
                        child: Container(
                          width: 10, height: 10,
                          decoration: const BoxDecoration(color: Colors.orangeAccent, shape: BoxShape.circle),
                        ),
                      ),
                    ]),
                    SizedBox(width: 4.w),
                  ]),
                ]),
                SizedBox(height: 14.h),
                // User info row
                Row(children: [
                  CircleAvatar(
                    radius: 26.r,
                    backgroundColor: Colors.white24,
                    child: const Icon(Icons.person_rounded, color: Colors.white, size: 30),
                  ),
                  SizedBox(width: 12.w),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text("مرحباً بك،",
                        style: TextStyle(color: Colors.white70, fontSize: 13.sp)),
                    Text("أم عبدالله المنصوري",
                        style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold, fontFamily: 'Tajawal')),
                  ]),
                ]),
                SizedBox(height: 16.h),
                // Stats row
                Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                  _StatChip(value: "3", label: "أطفال"),
                  Container(width: 1, height: 32, color: Colors.white24),
                  _StatChip(value: "12", label: "رحلة هذا الشهر"),
                  Container(width: 1, height: 32, color: Colors.white24),
                  _StatChip(value: "98%", label: "الالتزام"),
                ]),
              ]),
            ),
          ),
        ),

        // ── Scrollable content ──
        Positioned(
          top: headerH - cardOverlap,
          left: 0, right: 0,
          bottom: 0,
          child: SingleChildScrollView(
            padding: EdgeInsets.only(top: 0, bottom: 20.h),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // بطاقة الرحلة القادمة
                _SectionCard(
                  isDarkMode: isDarkMode,
                  surface: surface,
                  border: border,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text("🚌 الرحلة القادمة", style: TextStyle(
                          color: subText, fontSize: 13.sp, fontWeight: FontWeight.bold)),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(30),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text("قريباً", style: TextStyle(color: Colors.green, fontSize: 11.sp, fontWeight: FontWeight.bold)),
                      ),
                    ]),
                    SizedBox(height: 10.h),
                    Text("07:00 صباحاً",
                        style: TextStyle(color: primary, fontSize: 26.sp, fontWeight: FontWeight.bold, fontFamily: 'Tajawal')),
                    SizedBox(height: 4.h),
                    Text("السائق: أحمد الزروق  •  🚐 رقم اللوحة: ABC-123",
                        style: TextStyle(color: subText, fontSize: 12.sp)),
                    SizedBox(height: 14.h),
                    CustomButton(
                      title: "تتبع الباص الآن",
                      onTap: () {
                        // تتبع الباص
                      },
                    ),
                  ]),
                ),
                SizedBox(height: 16.h),

                // عنوان قسم الأطفال
                Text("أطفالي", style: AppTextStyles.heading(
                    color: isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                    .copyWith(fontSize: 16.sp)),
                SizedBox(height: 10.h),

                // قائمة الأطفال
                ...List.generate(3, (i) {
                  final names = ["عبدالله", "سارة", "محمد"];
                  final grades = ["الصف الثالث", "الصف الأول", "الروضة"];
                  final statuses = ["في المدرسة", "في الطريق", "في المنزل"];
                  final statusColors = [Colors.blue, Colors.orange, Colors.green];
                  final icons = [Icons.school_rounded, Icons.directions_bus_rounded, Icons.home_rounded];
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: border, width: 0.8),
                        boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: Row(children: [
                        CircleAvatar(
                          radius: 22.r,
                          backgroundColor: statusColors[i].withAlpha(30),
                          child: Icon(icons[i], color: statusColors[i], size: 22),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(names[i], style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14.sp,
                              color: isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
                          Text(grades[i], style: TextStyle(color: subText, fontSize: 12.sp)),
                        ])),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color: statusColors[i].withAlpha(20),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(statuses[i], style: TextStyle(color: statusColors[i], fontSize: 11.sp, fontWeight: FontWeight.bold)),
                        ),
                      ]),
                    ),
                  );
                }),
                SizedBox(height: 16.h),

                // بطاقات سريعة
                Text("الخدمات", style: AppTextStyles.heading(
                    color: isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)
                    .copyWith(fontSize: 16.sp)),
                SizedBox(height: 10.h),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 12.h,
                  childAspectRatio: 1.6,
                  children: [
                    _QuickCard(icon: Icons.history_rounded, label: "سجل الرحلات", color: Colors.indigo, surface: surface, border: border),
                    _QuickCard(icon: Icons.payment_rounded, label: "المدفوعات", color: Colors.teal, surface: surface, border: border),
                    _QuickCard(icon: Icons.report_problem_outlined, label: "تقديم شكوى", color: Colors.orange, surface: surface, border: border),
                    _QuickCard(icon: Icons.support_agent_rounded, label: "الدعم", color: Colors.purple, surface: surface, border: border),
                  ],
                ),
              ]),
            ),
          ),
        ),
      ]);
    });
  }
}

// ─────────────────────────────────────────────
// 🗂️ Drawer لولي الأمر
// ─────────────────────────────────────────────
class _ParentDrawer extends StatelessWidget {
  final BuildContext scaffoldContext;
  const _ParentDrawer({required this.scaffoldContext});

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final Color surface = isDarkMode ? AppColors.darkCard : Colors.white;
    final Color text = isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final Color header = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;
    final themeCubit = BlocProvider.of<ThemeCubit>(scaffoldContext);

    return Drawer(
      backgroundColor: surface,
      child: Column(children: [
        // Header
        Container(
          width: double.infinity,
          padding: EdgeInsets.only(top: 50.h, bottom: 20.h, left: 16.w, right: 16.w),
          color: header,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 30.r, backgroundColor: Colors.white24,
                child: Icon(Icons.person_rounded, size: 38.sp, color: Colors.white)),
            SizedBox(height: 12.h),
            Text("أم عبدالله المنصوري",
                style: AppTextStyles.heading(color: Colors.white).copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold)),
            SizedBox(height: 2.h),
            Text("ولي أمر • داربي", style: AppTextStyles.body(color: Colors.white70).copyWith(fontSize: 12.sp)),
          ]),
        ),

        // Items
        Expanded(child: ListView(padding: EdgeInsets.zero, children: [
          SizedBox(height: 8.h),
          _item(Icons.person_outline_rounded, "الملف الشخصي", text),
          _item(Icons.child_care_rounded, "إدارة الأطفال", text),
          _item(Icons.account_balance_wallet_outlined, "الاشتراكات", text),
          _item(Icons.history_rounded, "سجل الرحلات", text),
          _item(Icons.notifications_none_rounded, "الإشعارات", text),
          _item(Icons.report_outlined, "الشكاوى", text),
          Divider(color: isDarkMode ? AppColors.darkBorder : AppColors.lightBorder, indent: 16, endIndent: 16),

          // ضبط المظهر
          ListTile(
            leading: Icon(Icons.brightness_6_rounded, color: text, size: 22.sp),
            title: Text("ضبط المظهر", style: AppTextStyles.body(color: text).copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              _showThemeDialog(scaffoldContext, themeCubit);
            },
          ),

          // تسجيل الخروج
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Color(0xFFD32F2F), size: 22),
            title: Text("تسجيل الخروج",
                style: AppTextStyles.button(color: const Color(0xFFD32F2F)).copyWith(fontSize: 14.sp, fontWeight: FontWeight.bold)),
            onTap: () {
              Navigator.pop(context);
              _showLogoutDialog(scaffoldContext);
            },
          ),
        ])),
      ]),
    );
  }

  Widget _item(IconData icon, String title, Color color) => ListTile(
        leading: Icon(icon, color: color, size: 22),
        title: Text(title, style: AppTextStyles.body(color: color).copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500)),
        onTap: () {},
      );

  void _showThemeDialog(BuildContext ctx, ThemeCubit cubit) {
    showDialog(
      context: ctx,
      builder: (dCtx) => BlocProvider.value(
        value: cubit,
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (c, state) => Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              backgroundColor: Theme.of(c).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
              title: const Row(children: [
                Icon(Icons.palette_outlined, color: AppColors.lightPrimary),
                SizedBox(width: 8),
                Text("اختر مظهر التطبيق"),
              ]),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                RadioListTile<bool>(
                  title: const Text("الوضع المضيء"),
                  value: false,
                  groupValue: state.isDarkMode,
                  activeColor: AppColors.lightPrimary,
                  onChanged: (v) { if (v != null && state.isDarkMode) cubit.toggleTheme(); },
                ),
                RadioListTile<bool>(
                  title: const Text("الوضع المظلم"),
                  value: true,
                  groupValue: state.isDarkMode,
                  activeColor: AppColors.lightPrimary,
                  onChanged: (v) { if (v != null && !state.isDarkMode) cubit.toggleTheme(); },
                ),
              ]),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dCtx),
                  child: const Text("تم", style: TextStyle(color: AppColors.lightPrimary, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext ctx) {
    final nav = Navigator.of(ctx, rootNavigator: true);
    showDialog(
      context: ctx,
      barrierDismissible: false,
      builder: (dCtx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Theme.of(ctx).cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
          title: const Row(children: [
            Icon(Icons.logout_rounded, color: Color(0xFFD32F2F)),
            SizedBox(width: 8),
            Text("تأكيد تسجيل الخروج"),
          ]),
          content: const Text("هل أنت متأكد من تسجيل الخروج من داربي؟"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text("إلغاء", style: TextStyle(color: Colors.grey))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD32F2F), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r))),
              onPressed: () {
                Navigator.pop(dCtx);
                nav.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
              },
              child: const Text("خروج", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// 🔧 مكونات مساعدة
// ─────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String value, label;
  const _StatChip({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 2.h),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.w500)),
      ]);
}

class _SectionCard extends StatelessWidget {
  final bool isDarkMode;
  final Color surface, border;
  final Widget child;
  const _SectionCard({required this.isDarkMode, required this.surface, required this.border, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(color: border, width: 0.8),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(15), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: child,
      );
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color, surface, border;
  const _QuickCard({required this.icon, required this.label, required this.color, required this.surface, required this.border});

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: border, width: 0.8),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: () {},
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(color: color.withAlpha(25), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            SizedBox(height: 8.h),
            Text(label, style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary)),
          ]),
        ),
      );
}