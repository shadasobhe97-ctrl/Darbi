import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import 'driver_pending_screen.dart';

class DriverMainVehicleScreen extends StatefulWidget {
  // ← استلام البيانات من DriverIdentityScreen
  final String nationalId;
  final String licenseNumber;
  final String licenseExpiry;
  final String gender;
  final File licenseImage;
  final File criminalRecordImage;

  const DriverMainVehicleScreen({
    super.key,
    required this.nationalId,
    required this.licenseNumber,
    required this.licenseExpiry,
    required this.gender,
    required this.licenseImage,
    required this.criminalRecordImage,
  });

  @override
  State<DriverMainVehicleScreen> createState() =>
      _DriverMainVehicleScreenState();
}

class _DriverMainVehicleScreenState extends State<DriverMainVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _vehicleModelController = TextEditingController();
  final _plateNumberController = TextEditingController();
  final _manufactureYearController = TextEditingController();
  final _passengerCountController = TextEditingController();

  File? _vehicleRegistrationImage; // كتيب المركبة
  File? _vehicleImage;             // صورة المركبة

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _vehicleModelController.dispose();
    _plateNumberController.dispose();
    _manufactureYearController.dispose();
    _passengerCountController.dispose();
    super.dispose();
  }

  // فتح الكاميرا أو الاستديو
  Future<void> _pickImage(bool isRegistration) async {
    final choice = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('التقاط صورة بالكاميرا'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من الاستديو'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (choice == null) return;

    final XFile? picked = await _picker.pickImage(
      source: choice,
      imageQuality: 80,
    );

    if (picked != null) {
      setState(() {
        if (isRegistration) {
          _vehicleRegistrationImage = File(picked.path);
        } else {
          _vehicleImage = File(picked.path);
        }
      });
    }
  }

  void _submitAllData() {
    if (!_formKey.currentState!.validate()) return;

    if (_vehicleRegistrationImage == null || _vehicleImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء رفع صورة كتيب المركبة وصورة المركبة'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    // هنا لاحقاً ترسلين كل البيانات للسيرفر:
    // بيانات الهوية جات من widget.nationalId, widget.licenseNumber ...إلخ
    // بيانات المركبة من الكنترولرات
    // الصور كلها جاهزة

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const DriverPendingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;
    final bgColor =
        isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final surfaceColor = isDarkMode ? AppColors.darkCard : AppColors.lightSurface;
    final textColor =
        isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subTextColor =
        isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final borderColor = isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'بيانات المركبة الأساسية',
          style:
              AppTextStyles.heading(color: textColor).copyWith(fontSize: 18.sp),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 10.h),
                      Text(
                        'أدخل بيانات الحافلة أو المركبة الرئيسية التي ستعمل بها',
                        style: AppTextStyles.body(color: subTextColor),
                      ),
                      SizedBox(height: 24.h),

                      CustomTextField(
                        label: 'نوع وموديل المركبة',
                        hint: 'مثال: هيونداي H1، تويوتا هايس',
                        prefixIcon: Icons.bus_alert_outlined,
                        controller: _vehicleModelController,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'نوع المركبة مطلوب' : null,
                      ),
                      SizedBox(height: 16.h),

                      CustomTextField(
                        label: 'رقم اللوحة المعدنية',
                        hint: 'مثال: 5-12345 أو ج ت 1234',
                        prefixIcon: Icons.tag,
                        controller: _plateNumberController,
                        validator: (v) =>
                            v == null || v.isEmpty ? 'رقم اللوحة مطلوب' : null,
                      ),
                      SizedBox(height: 16.h),

                      CustomTextField(
                        label: 'عدد الركاب (السعة الاستيعابية)',
                        hint: 'مثال: 11 أو 24 راكب',
                        prefixIcon: Icons.airline_seat_recline_normal_rounded,
                        controller: _passengerCountController,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'عدد الركاب مطلوب';
                          final count = int.tryParse(v);
                          if (count == null || count <= 0 || count > 50)
                            return 'أدخل عدد ركاب منطقي (1-50)';
                          return null;
                        },
                      ),
                      SizedBox(height: 16.h),

                      CustomTextField(
                        label: 'سنة الصنع',
                        hint: 'مثال: 2018',
                        prefixIcon: Icons.calendar_today_outlined,
                        controller: _manufactureYearController,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'سنة الصنع مطلوبة';
                          final year = int.tryParse(v);
                          if (year == null ||
                              year < 1990 ||
                              year > DateTime.now().year + 1)
                            return 'أدخل سنة صنع منطقية';
                          return null;
                        },
                      ),
                      SizedBox(height: 28.h),

                      Text(
                        'صور ومستندات المركبة',
                        style: AppTextStyles.body(color: textColor)
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 12.h),

                      _buildUploadCard(
                        title: 'صورة كتيب المركبة',
                        subtitle: 'اضغط للتصوير أو الرفع من الاستديو',
                        image: _vehicleRegistrationImage,
                        icon: Icons.camera_alt_outlined,
                        primaryColor: primaryColor,
                        surfaceColor: surfaceColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        borderColor: borderColor,
                        onTap: () => _pickImage(true),
                      ),
                      SizedBox(height: 12.h),

                      _buildUploadCard(
                        title: 'صورة المركبة الخارجية',
                        subtitle: 'اضغط للتصوير أو الرفع من الاستديو',
                        image: _vehicleImage,
                        icon: Icons.directions_bus_rounded,
                        primaryColor: primaryColor,
                        surfaceColor: surfaceColor,
                        textColor: textColor,
                        subTextColor: subTextColor,
                        borderColor: borderColor,
                        onTap: () => _pickImage(false),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: CustomButton(
                title: 'إنهاء وإرسال للمراجعة',
                onTap: _submitAllData,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadCard({
    required String title,
    required String subtitle,
    required File? image,
    required IconData icon,
    required Color primaryColor,
    required Color surfaceColor,
    required Color textColor,
    required Color subTextColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(16.r),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(15.r),
          border: Border.all(
            color: image != null ? primaryColor : borderColor,
            width: image != null ? 1.5 : 1.0,
          ),
        ),
        child: image != null
            ? Stack(
                alignment: Alignment.topLeft,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10.r),
                    child: Image.file(
                      image,
                      width: double.infinity,
                      height: 120.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text(
                      'تم الرفع — اضغط للتغيير',
                      style: TextStyle(color: Colors.white, fontSize: 11.sp),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  Icon(icon, color: primaryColor, size: 36.sp),
                  SizedBox(height: 8.h),
                  Text(
                    title,
                    style: AppTextStyles.body(color: textColor).copyWith(
                        fontWeight: FontWeight.bold, fontSize: 13.sp),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                        color: subTextColor.withOpacity(0.6), fontSize: 12.sp),
                  ),
                ],
              ),
      ),
    );
  }
}