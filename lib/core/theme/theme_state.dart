part of 'theme_cubit.dart';

class ThemeState {
  // 🎨 كائن الـ ThemeData الذي يحمل كل الألوان والخطوط للثيم النشط (لايت أو دارك)
  final ThemeData themeData;

  // 🌙 متغير منطقي (True/False):
  // لو true -> يعني التطبيق حالياً في الوضع المظلم (Dark Mode)
  // لو false -> يعني التطبيق حالياً في الوضع المضيء (Light Mode)
  // 💡 فائدته: نربطوا بيه خاصية الـ groupValue داخل الـ RadioListTile في الديالوج عشان الراديو يتعلم تلقائياً
  final bool isDarkMode;

  // الـ Constructor الأساسي لبناء الستيت وتمرير البيانات
  ThemeState({
    required this.themeData, 
    required this.isDarkMode,
  });
}