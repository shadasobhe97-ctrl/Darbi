class UserModel {
  final int id; // 👈 غيرناه لـ int مباشرة
  final String fullName;
  final String phoneNumber;
  final String? avatarUrl;
  final int roleId;
  final String token;
  final String? status; // 👈 مضافة هنا كـ Nullable

  UserModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.avatarUrl,
    required this.roleId,
    required this.token,
    this.status, 
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // ⚠️ ملاحظة ليكي ولصاحبتك متع الباكيند: 
    // لازم جواب السيرفر (الـ JSON) يكون فيه نفس الأسماء هادي بالظبط: 'id', 'full_name'.. إلخ
    return UserModel(
      id: json['id'] as int, // 👈 يستقبل كـ int مباشرة
      fullName: json['full_name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      avatarUrl: json['avatar_url'],
      roleId: json['role_id'] ?? 1,
      token: json['token'] ?? '',
      status: json['status'],
    );
  }
}