import 'package:darpi/features/parent/cubit/parent_cubit.dart';
import 'package:darpi/features/parent/screen/home_screen.dart';
import 'package:darpi/features/parent/states/parent_state.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_map/flutter_map.dart';

import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/widgets/custom_button.dart';


class ParentLocationScreen extends StatefulWidget {
  const ParentLocationScreen({super.key});

  @override
  State<ParentLocationScreen> createState() => _ParentLocationScreenState();
}

class _ParentLocationScreenState extends State<ParentLocationScreen> {
  // إحداثيات افتراضية تبدأ بها الخريطة حتى يتم جلب الموقع الفعلي
  LatLng _selectedLocation = const LatLng(32.885353, 13.180161);
  final MapController _mapController = MapController();
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _determinePosition(); // جلب موقع ولي الأمر تلقائياً عند فتح الشاشة
  }

  // دالة طلب الصلاحيات وجلب الموقع الحالي لولي الأمر
  Future<void> _determinePosition() async {
    if (!mounted) return;
    setState(() => _isLoadingLocation = true);

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!mounted) return;
      if (!serviceEnabled) {
        _showSnackBar('الرجاء تفعيل خدمات الموقع (GPS) في الهاتف.');
        setState(() => _isLoadingLocation = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (!mounted) return;
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (!mounted) return;
        if (permission == LocationPermission.denied) {
          _showSnackBar('تم رفض صلاحية الوصول للموقع.');
          setState(() => _isLoadingLocation = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        _showSnackBar('صلاحيات الموقع مرفوضة، يرجى تفعيلها من الإعدادات.');
        setState(() => _isLoadingLocation = false);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );

      if (!mounted) return;
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      _mapController.move(_selectedLocation, 15.0);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingLocation = false);
      _showSnackBar('حدث خطأ أثناء جلب موقعك الحالي.');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  // دالة إرسال الموقع النهائي للكيوبت مع دعم التخطي (Skip)
  void _submitLocation({bool isSkip = false}) {
    if (isSkip) {
      // في حال التخطي نرسل قيم صفرية للكيوبت والسيرفر
      context.read<ParentRegistrationCubit>().submitParentLocation(
            latitude: 0.0,
            longitude: 0.0,
          );
    } else {
      // إرسال الموقع الفعلي المحدد على الخريطة
      context.read<ParentRegistrationCubit>().submitParentLocation(
            latitude: _selectedLocation.latitude,
            longitude: _selectedLocation.longitude,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDarkMode ? AppColors.darkBackground : AppColors.lightBackground;
    final textColor = isDarkMode ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final subTextColor = isDarkMode ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final primaryColor = isDarkMode ? AppColors.darkPrimary : AppColors.lightPrimary;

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
          'موقع المنزل',
          style: AppTextStyles.heading(color: textColor).copyWith(fontSize: 18.sp),
        ),
        centerTitle: true,
        actions: [
          // زر التخطي (Skip) لولي الأمر
          TextButton(
            onPressed: () => _submitLocation(isSkip: true),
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
      body: BlocConsumer<ParentRegistrationCubit, ParentRegistrationState>(
        listener: (context, state) {
          if (state is ParentRegistrationSuccess) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const ParentHomeScreen()),
              (route) => false,
            );
          } else if (state is ParentRegistrationError) {
            _showSnackBar(state.message);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'حدد موقع منزلك بدقة',
                        style: AppTextStyles.body(color: textColor).copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16.sp,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'اضغط على الخريطة لتغيير مكان دبوس المنزل، أو يمكنك التخطي والمتابعة.',
                        style: AppTextStyles.body(color: subTextColor).copyWith(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ),
                
                // الخريطة التفاعلية (OpenStreetMap)
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 24.w),
                    decoration: BoxDecoration(
                      color: isDarkMode ? AppColors.darkCard : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: isDarkMode ? AppColors.darkBorder : AppColors.lightBorder,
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
                              initialZoom: 14.0,
                              onTap: (tapPosition, point) {
                                setState(() {
                                  _selectedLocation = point;
                                });
                              },
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.darpi.app',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _selectedLocation,
                                    width: 60.w,
                                    height: 60.h,
                                    child: const Icon(
                                      Icons.location_on,
                                      size: 45,
                                      color: Colors.redAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          
                          // زر عائم لإعادة الكاميرا للموقع الحالي
                          Positioned(
                            bottom: 16.h,
                            right: 16.w,
                            child: FloatingActionButton(
                              mini: true,
                              backgroundColor: primaryColor,
                              onPressed: _determinePosition,
                              child: _isLoadingLocation
                                  ? SizedBox(
                                      width: 18.w,
                                      height: 18.h,
                                      child: const CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.my_location, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // زر التأكيد النهائي
                Padding(
                  padding: EdgeInsets.all(24.w),
                  child: CustomButton(
                    title: 'تأكيد الموقع وحفظ',
                    isLoading: state is ParentRegistrationLoading,
                    onTap: () => _submitLocation(isSkip: false),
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