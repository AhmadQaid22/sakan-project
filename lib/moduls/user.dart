class User {
  final int id;
  final String firstName;
  final String lastName;
  final String role;
  final String phoneNumber;
  final String imageUrl;
  final String balance; // يمكن إضافة حقول أخرى حسب الحاجة (مثل phone_number)

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.phoneNumber,
    required this.imageUrl,
    required this.balance,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      firstName: json['first_name'] as String,
      lastName: json['last_name'] as String,
      imageUrl: json['profile_image_path'] as String,
      role: json['role'] as String,
      phoneNumber: json['phone_number'] as String,
      balance: json['balance'] as String,
    );
  }
}
// استخدم نفس فئة User لـ Tenant، أو أنشئ فئة Tenant منفصلة إذا كانت الحقول مختلفة جذرياً.