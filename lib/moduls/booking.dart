import 'package:sakan/moduls/Apertment.dart';
import 'package:sakan/moduls/user.dart';

class Booking {
  final int id;
  final String fullName;
  final String phoneNumber;
  final int tenantId;
  final int apartmentId;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final Apartment apartment; // العلاقة مع الشقة   // العلاقة مع المستخدمين (قد يكون مالك/مدير)

  Booking({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.tenantId,
    required this.apartmentId,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.apartment,
  });

  // دالة المصنع (Factory) لتحويل JSON إلى كائن Booking
  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as int,
      fullName: json['full_Name'] as String, // لاحظ حالة الأحرف في 'full_Name'
      phoneNumber: json['phone_number'] as String,
      tenantId: json['tenant_id'] as int,
      apartmentId: json['apartment_id'] as int,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      status: json['status'] as String,
      apartment: Apartment.fromJson(json['apartment']),
      // users: (json['users'] as List)
      //     .map((i) => User.fromJson(i as Map<String, dynamic>))
      //     .toList(),
    );
  }
}