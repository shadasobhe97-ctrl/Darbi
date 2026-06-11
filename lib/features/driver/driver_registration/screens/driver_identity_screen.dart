import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../cubit/driver_registration_cubit.dart';
import 'driver_main_vehicle_screen.dart';

class DriverIdentityScreen extends StatefulWidget {
  const DriverIdentityScreen({super.key});

  @override
  State<DriverIdentityScreen> createState() => _DriverIdentityScreenState();
}

class _DriverIdentityScreenState extends State<DriverIdentityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nationalIdController = TextEditingController();
  final _licenseNumberController = TextEditingController();

  DateTime? _licenseExpiryDate;
  String? _selectedGender;
  final List<String> _genderOptions = ['ذكر', 'أنثى'];

  File? _licenseImage;
  File? _passportImage;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _nationalIdController.dispose();
    _licenseNumberController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(bool isLicense) async {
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
        if (isLicense) {
          _licenseImage = File(picked.path);
        } else {
          _passportImage = File(picked.path);
        }
      });
    }
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
    );
    if (picked != null) setState(() => _licenseExpiryDate = picked);
  }

  void _proceedToVehicleStep() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedGender == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('الرجاء تحديد الجنس'),
          backgroundColor: Colors.redAccent));
      return;
    }

    if (_licenseExpiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('الرجاء تحديد تاريخ انتهاء الرخصة'),
          backgroundColor: Colors.redAccent));
      return;
    }

    if (_licenseImage == null || _passportImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('الرجاء رفع صورة الرخصة وصورة جواز السفر'),
          backgroundColor: Colors.redAccent));
      return;
    }

    // حفظ البيانات في الكيوبت
    context.read<DriverRegistrationCubit>().submitIdentity(
      nationalId: _nationalIdController.text.trim(),
      licenseNumber: _licenseNumberController.text.trim(),
      licenseExpiry: _licenseExpiryDate!.toIso8601String(),
      gender: _selectedGender!,
      licenseImagePath: _licenseImage!.path,
      passportPath: _passportImage!.path,
    );

    // 1️⃣ أولاً: جلب النسخة الحالية من الكيوبت اللي شغالين عليه توا
    final registrationCubit = context.read<DriverRegistrationCubit>();

    // 2️⃣ ثانياً: تمرير نفس النسخة للشاشة الجاية عشان تقراها بدون إيرور
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: registrationCubit, // نمرروا نفس الكيوبت الحالي بالملي
          child: const DriverMainVehicleScreen(), 
        ),
      ),
    );
  } // 👈 هنا تم إغلاق الدالة الصح اللي كانت مسببة الإيرور

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final primaryColor =
        isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;
    final bgColor =
        isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor =
        isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subTextColor =
        isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor =
        isDarkMode ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor =
        isDarkMode ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      backgroundColor: bgColor,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: textColor, size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('بيانات الهوية والرخصة',
            style: AppTextStyles.heading(color: textColor)
                .copyWith(fontSize: 18.sp)),
        centerTitle: true,
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 24.h),
        child: CustomButton(
          title: 'التالي — بيانات المركبة',
          onTap: _proceedToVehicleStep,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 16.h),
                Text('أدخل بياناتك الشخصية ووثائقك الرسمية',
                    style: AppTextStyles.body(color: subTextColor)),
                SizedBox(height: 24.h),

                CustomTextField(
                  label: 'رقم الهوية الوطنية',
                  hint: 'أدخل رقم هويتك',
                  prefixIcon: Icons.badge_outlined,
                  controller: _nationalIdController,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'رقم الهوية مطلوب' : null,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  label: 'رقم رخصة القيادة',
                  hint: 'أدخل رقم الرخصة',
                  prefixIcon: Icons.credit_card_outlined,
                  controller: _licenseNumberController,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'رقم الرخصة مطلوب' : null,
                ),
                SizedBox(height: 16.h),

                // تاريخ انتهاء الرخصة
                Text('تاريخ انتهاء الرخصة',
                    style: AppTextStyles.body(color: textColor).copyWith(
                        fontWeight: FontWeight.bold, fontSize: 14.sp)),
                SizedBox(height: 8.h),
                GestureDetector(
                  onTap: _selectExpiryDate,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.w, vertical: 14.h),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(15.r),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today_outlined,
                            color: primaryColor, size: 20.sp),
                        SizedBox(width: 12.w),
                        Text(
                          _licenseExpiryDate == null
                              ? 'اضغط لاختيار التاريخ'
                              : '${_licenseExpiryDate!.day}/${_licenseExpiryDate!.month}/${_licenseExpiryDate!.year}',
                          style: TextStyle(
                            color: _licenseExpiryDate == null
                                ? subTextColor
                                : textColor,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                // الجنس
                Text('الجنس',
                    style: AppTextStyles.body(color: textColor).copyWith(
                        fontWeight: FontWeight.bold, fontSize: 14.sp)),
                SizedBox(height: 8.h),
                Row(
                  children: _genderOptions.map((gender) {
                    final isSelected = _selectedGender == gender;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () =>
                            setState(() => _selectedGender = gender),
                        child: Container(
                          margin: EdgeInsets.only(
                              left: gender == 'ذكر' ? 8.w : 0),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          decoration: BoxDecoration(
                            color: isSelected ? primaryColor : surfaceColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color:
                                  isSelected ? primaryColor : borderColor,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                gender == 'ذكر' ? Icons.male : Icons.female,
                                color: isSelected
                                    ? Colors.white
                                    : primaryColor,
                                size: 20.sp,
                              ),
                              SizedBox(width: 6.w),
                              Text(gender,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : textColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                  )),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                SizedBox(height: 24.h),

                // رفع الوثائق
                Text('رفع الوثائق المطلوبة',
                    style: AppTextStyles.body(color: textColor).copyWith(
                        fontWeight: FontWeight.bold, fontSize: 14.sp)),
                SizedBox(height: 12.h),

                _buildUploadCard(
                  title: 'صورة رخصة القيادة',
                  subtitle: 'اضغط للتصوير أو الرفع من الاستديو',
                  image: _licenseImage,
                  icon: Icons.drive_eta_outlined,
                  primaryColor: primaryColor,
                  surfaceColor: surfaceColor,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  borderColor: borderColor,
                  onTap: () => _pickImage(true),
                ),
                SizedBox(height: 12.h),

                _buildUploadCard(
                  title: 'صورة جواز السفر',
                  subtitle: 'اضغط للتصوير أو الرفع من الاستديو',
                  image: _passportImage,
                  icon: Icons.book_outlined,
                  primaryColor: primaryColor,
                  surfaceColor: surfaceColor,
                  textColor: textColor,
                  subTextColor: subTextColor,
                  borderColor: borderColor,
                  onTap: () => _pickImage(false),
                ),

                SizedBox(height: 32.h),
              ],
            ),
          ),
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
                    child: Image.file(image,
                        width: double.infinity,
                        height: 120.h,
                        fit: BoxFit.cover),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6.r),
                    ),
                    child: Text('تم الرفع — اضغط للتغيير',
                        style:
                            TextStyle(color: Colors.white, fontSize: 11.sp)),
                  ),
                ],
              )
            : Column(
                children: [
                  Icon(icon, color: primaryColor, size: 36.sp),
                  SizedBox(height: 8.h),
                  Text(title,
                      style: AppTextStyles.body(color: textColor).copyWith(
                          fontWeight: FontWeight.bold, fontSize: 13.sp)),
                  SizedBox(height: 4.h),
                  Text(subtitle,
                      style: TextStyle(
                          color: subTextColor.withOpacity(0.6),
                          fontSize: 12.sp)),
                ],
              ),
      ),
    );
  }
}