import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';
import '../cubit/driver_registration_cubit.dart';
import '../cubit/driver_registration_state.dart';
import '../../screen/home_screen.dart'; // 🧪 مؤقت للتجربة — بدله بـ driver_pending_screen.dart عند الربط

class DriverLocationScreen extends StatefulWidget {
  const DriverLocationScreen({super.key});

  @override
  State<DriverLocationScreen> createState() => _DriverLocationScreenState();
}

class _DriverLocationScreenState extends State<DriverLocationScreen> {
  // إحداثيات افتراضية (طرابلس مثلاً) تبدأ بها الخريطة حتى يتم جلب الموقع الفعلي
  LatLng _selectedLocation = const LatLng(32.885353, 13.180161);
  final MapController _mapController = MapController();
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _determinePosition(); // جلب موقع السائق الحالي فور فتح الشاشة
  }

  // 🛠️ دالة طلب الصلاحيات وجلب الموقع الحالي للسائق مصلحة بالكامل ومحمية من الـ Crash
  Future<void> _determinePosition() async {
    // التحقق من حالة الشاشة قبل البدء
    if (!mounted) return;

    setState(() {
      _isLoadingLocation = true;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnackBar('الرجاء تفعيل خدمات الموقع (GPS) في الهاتف.');
        if (!mounted) return;
        setState(() => _isLoadingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnackBar('تم رفض صلاحية الوصول للموقع.');
          if (!mounted) return;
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnackBar(
          'صلاحيات الموقع مرفوضة دائماً، يرجى تفعيلها من الإعدادات.',
        );
        if (!mounted) return;
        setState(() => _isLoadingLocation = false);
        return;
      }

      // جلب الإحداثيات الحالية بدقة مقبولة وسرعة عالية
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // حماية الـ setState للتأكد أن المستخدم لم يغلق الشاشة أثناء الجلب
      if (!mounted) return;

      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      // تحريك الكاميرا إلى موقع السائق الفعلي المكتشف
      _mapController.move(_selectedLocation, 15.0);
    } catch (e) {
      // حماية الـ setState في حالة حدوث أي خطأ (Catch)
      if (!mounted) return;
      setState(() => _isLoadingLocation = false);
      _showSnackBar('حدث خطأ أثناء جلب موقعك الحالي.');
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  // دالة إنهاء التسجيل وإرسال البيانات للكيوبت
  void _submitData({bool isSkip = false}) {
    if (isSkip) {
      context.read<DriverRegistrationCubit>().submitFullRegistration(
        latitude: 0.0,
        longitude: 0.0,
      );
    } else {
      context.read<DriverRegistrationCubit>().submitFullRegistration(
        latitude: _selectedLocation.latitude,
        longitude: _selectedLocation.longitude,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDarkMode
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final textColor = isDarkMode
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subTextColor = isDarkMode
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final primaryColor = isDarkMode
        ? AppColors.darkPrimary
        : AppColors.lightPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'تحديد نطاق العمل',
          style: AppTextStyles.heading(
            color: textColor,
          ).copyWith(fontSize: 18.sp),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => _submitData(isSkip: true),
            child: Text(
              'تخطي',
              style: TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 14.sp,
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: BlocConsumer<DriverRegistrationCubit, DriverRegistrationState>(
        listener: (context, state) {
          if (state is DriverRegistrationSuccess ||
              state is DriverAllDataSent) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const DriverHomeScreen()),
              (route) => false,
            );
          } else if (state is DriverRegistrationError) {
            _showSnackBar(state.message);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 16.h,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'حدد موقع انطلاقك المعتاد',
                        style: AppTextStyles.body(color: textColor).copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'يمكنك النقر على الخريطة لتغيير دبوس الموقع وتحريكه بدقة.',
                        style: AppTextStyles.body(
                          color: subTextColor,
                        ).copyWith(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 24.w),
                    decoration: BoxDecoration(
                      color: isDarkMode
                          ? AppColors.darkCard
                          : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isDarkMode
                            ? AppColors.darkBorder
                            : AppColors.lightBorder,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: Stack(
                        children: [
                          FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _selectedLocation,
                              initialZoom: 13.0,
                              onTap: (tapPosition, point) {
                                if (!mounted) return;
                                setState(() {
                                  _selectedLocation = point;
                                });
                              },
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.darpi.app', 
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _selectedLocation,
                                    width: 80.w,
                                    height: 80.h,
                                    child: Icon(
                                      Icons.location_on,
                                      size: 40.sp,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          Positioned(
                            bottom: 16.h,
                            right: 16.w,
                            child: FloatingActionButton(
                              mini: true,
                              backgroundColor: primaryColor,
                              onPressed: _determinePosition,
                              child: _isLoadingLocation
                                  ? SizedBox(
                                      width: 20.w,
                                      height: 20.h,
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.my_location,
                                      color: Colors.white,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: CustomButton(
                    title: 'إنهاء وإرسال للمراجعة',
                    isLoading: state is DriverRegistrationLoading,
                    onTap: () => _submitData(isSkip: false),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}