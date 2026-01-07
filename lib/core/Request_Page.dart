import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:get/utils.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:sakan/core/requestDone.dart';
import 'package:sakan/providers/themeController.dart';

class RequestPage extends StatefulWidget {
  const RequestPage({
    super.key,
    required this.apartmentId,
    required this.totalRent,
  });

  final int apartmentId;
  final double totalRent;

  @override
  State<RequestPage> createState() => RequestPageState();
}

class RequestPageState extends State<RequestPage> {
  DateTime? _startDate = DateTime.now();
  DateTime? _endDate = DateTime.now();

  // متحكمات النصوص لعرض التواريخ في حقول الإدخال
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: isStart
          ? _startDate ?? DateTime.now()
          : _endDate ??
                _startDate ??
                DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(), // لا يمكن الحجز قبل اليوم
      lastDate: DateTime.now().add(
        const Duration(days: 365 * 2),
      ), // سنتان للأمام
    );

    if (pickedDate != null) {
      setState(() {
        if (isStart) {
          _startDate = pickedDate;
          _startDateController.text = DateFormat(
            'yyyy-MM-dd',
          ).format(_startDate!);

          // تأكد أن تاريخ الانتهاء لا يسبق تاريخ البدء
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = _startDate!.add(
              const Duration(days: 1),
            ); // اضبط الانتهاء على اليوم التالي
            _endDateController.text = DateFormat(
              'yyyy-MM-dd',
            ).format(_endDate!);
          } else if (_endDate == null) {
            // قم بضبط تاريخ الانتهاء على اليوم التالي افتراضياً
            _endDate = _startDate!.add(const Duration(days: 1));
            _endDateController.text = DateFormat(
              'yyyy-MM-dd',
            ).format(_endDate!);
          }
        } else {
          // تأكد أن تاريخ الانتهاء لا يسبق تاريخ البدء
          if (_startDate != null && pickedDate.isBefore(_startDate!)) {
            // يمكن عرض رسالة خطأ هنا
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('تاريخ الانتهاء لا يمكن أن يسبق تاريخ البدء.'),
              ),
            );
            return;
          }
          _endDate = pickedDate;
          _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate!);
        }
      });
    }
  }

  int calculateDaysBetween(DateTime from, DateTime to) {
    final difference = to.difference(from).inDays;
    return difference;
  }

  final String _baseUrl = 'http://10.0.2.2:8000/api/bookings';

  Future<Map<String, dynamic>> registerBooking({
    required String fullname,
    required String phoneNumber,
    required int apartmentId,
    required String startDate,
    required String endtDate,
  }) async {
    final url = Uri.parse(_baseUrl);

    GetStorage storage = GetStorage();
    String userToken = storage.read("auth_token");

    print(fullname);
    print(phoneNumber);
    print(apartmentId);
    print(startDate);
    print(endtDate);

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $userToken',
        },
        body: jsonEncode({
          'full_Name': fullname,
          'phone_number': phoneNumber,
          'apartment_id': apartmentId,
          'start_date': startDate,
          'end_date': endtDate,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        print("booking  saccess  ========  <  ===========");
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => Requestdone()),
          ModalRoute.withName('/'),
        );
        return {
          'success': true,
          'data': jsonDecode(response.body),
          'message': 'تم التسجيل بنجاح',
        };
      } else {
        print("booking  failed  ========  <  ===========");

        return {
          'success': false,
          'message': jsonDecode(response.body)['message'] ?? 'فشل التسجيل',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'حدث خطأ في الاتصال: $e'};
    }
  }

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formkey = GlobalKey<FormState>();
  final GlobalKey<FormState> _formkeyforDate = GlobalKey<FormState>();

  int calculateMonthsCeiling(DateTime date1, DateTime date2) {
    // 1. تحديد التاريخ الأقدم والأحدث
    DateTime earlierDate = date1.isBefore(date2) ? date1 : date2;
    DateTime laterDate = date1.isBefore(date2) ? date2 : date1;

    // إذا كان التاريخان متطابقين أو الفرق أقل من يوم، تكون المدة صفراً
    if (earlierDate.isAtSameMomentAs(laterDate) ||
        laterDate.difference(earlierDate).inDays == 0) {
      return 0;
    }

    // 2. حساب الفرق الأولي بالأشهر الكاملة (نفس المنطق السابق)
    int yearsDifference = laterDate.year - earlierDate.year;
    int monthsDifference =
        (yearsDifference * 12) + laterDate.month - earlierDate.month;

    // ضبط الحساب: إذا كان يوم التاريخ الأحدث أصغر من يوم التاريخ الأقدم، ننقص شهراً (لأنه لم يكتمل بعد).
    if (laterDate.day < earlierDate.day) {
      monthsDifference--;
    }
    DateTime endOfFullMonths = DateTime(
      earlierDate.year,
      earlierDate.month + monthsDifference,
      earlierDate.day,
    );
    if (laterDate.isAfter(endOfFullMonths)) {
      monthsDifference++;
    }

    return monthsDifference > 0 ? monthsDifference : 1;
  }

  ThemeController themeController = ThemeController();

  @override
  Widget build(BuildContext context) {
    bool isDark = themeController.themeMode == ThemeMode.dark ? true : false;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: isDark ? Color(0xff1e1e1e) : Color(0xFFE8E8E8),
        appBar: AppBar(
          backgroundColor: isDark ? Color(0xff1e1e1e) : Color(0xFFE8E8E8),
          title: Text(
            "Confirm Request",
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? Color(0xFF414141) : Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Container(
                        padding: EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Contact Details',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Full name",
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            SizedBox(height: 5),
                            Form(
                              key: _formkey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextFormField(
                                    controller: _nameController,
                                    validator: (value) {
                                      if (value!.isEmpty) {
                                        return "Please enter full name!";
                                      }

                                      return null;
                                    },
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                    decoration: InputDecoration(
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 0,
                                          color: isDark
                                              ? Color.fromARGB(255, 0, 0, 0)
                                              : Color(0xFFE8E8E8),
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 0,
                                          color: isDark
                                              ? Color.fromARGB(255, 0, 0, 0)
                                              : Color(0xFFE8E8E8),
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 0,
                                          color: isDark
                                              ? Color.fromARGB(255, 0, 0, 0)
                                              : Color(0xFFE8E8E8),
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      fillColor: isDark
                                          ? Color.fromARGB(255, 0, 0, 0)
                                          : Color(0xFFE8E8E8),
                                      filled: true,
                                    ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    "phone number",
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  TextFormField(
                                    validator: (value) {
                                      if (value!.isEmpty) {
                                        return "Please enter phone number!";
                                      } else if (value.isNum == false) {
                                        return "this form have to be a number!";
                                      }

                                      return null;
                                    },
                                    controller: _phoneController,
                                    style: TextStyle(
                                      color: isDark
                                          ? Colors.white
                                          : Colors.black,
                                    ),
                                    decoration: InputDecoration(
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 0,
                                          color: isDark
                                              ? Color.fromARGB(255, 0, 0, 0)
                                              : Color(0xFFE8E8E8),
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 0,
                                          color: isDark
                                              ? Color.fromARGB(255, 0, 0, 0)
                                              : Color(0xFFE8E8E8),
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      border: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 0,
                                          color: isDark
                                              ? Color.fromARGB(255, 0, 0, 0)
                                              : Color(0xFFE8E8E8),
                                        ),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(15),
                                        ),
                                      ),
                                      fillColor: isDark
                                          ? Color.fromARGB(255, 0, 0, 0)
                                          : Color(0xFFE8E8E8),
                                      filled: true,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Color(0xFF414141) : Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Form(
                        key: _formkeyforDate,
                        child: Column(
                          children: [
                            _buildDateField(
                              isDark: isDark,
                              context,
                              controller: _startDateController,
                              label: "start date",
                              icon: Icons.calendar_today,
                              onTap: () {
                                _selectDate(context, true);
                              },
                            ),
                            const SizedBox(height: 16.0),
                            _buildDateField(
                              isDark: isDark,
                              context,
                              controller: _endDateController,
                              label: "end date",
                              icon: Icons.calendar_month,
                              onTap: () {
                                _selectDate(context, false);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      height: 145,
                      width: 400,
                      decoration: BoxDecoration(
                        color: isDark ? Color(0xFF414141) : Colors.white,
                        borderRadius: BorderRadius.all(Radius.circular(15)),
                      ),
                      padding: EdgeInsets.only(left: 16, top: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Booking Summary",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Padding(padding: EdgeInsets.only(top: 8)),
                          Text(
                            "You are reruesting details for 1 propereties",
                            style: TextStyle(
                              fontSize: 16,
                              color: Color(0xFF76787B),
                            ),
                          ),
                          Padding(padding: EdgeInsets.only(top: 10)),
                          Divider(
                            color: Color(0xFFE8E8E8),
                            endIndent: 15,
                            thickness: 1,
                          ),
                          Padding(padding: EdgeInsets.only(top: 8)),
                          Row(
                            children: [
                              Text(
                                "Total Monthly Rent",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                              Padding(
                                padding: EdgeInsetsGeometry.only(right: 140),
                              ),
                              Text(
                                "\$${widget.totalRent.toInt() * calculateDaysBetween(_startDate!, _endDate!)}",
                                style: TextStyle(
                                  color:isDark ? Color.fromARGB(255, 155, 151, 212) : Color(0xFF4E45DC),
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Text("${calculateMonthsCeiling(_startDate!, _endDate!)}"),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
                child: Container(
                  padding: EdgeInsets.all(16),
                  color: isDark ? Color(0xFF414141) : Colors.white,
                  height: 80,
                  width: 80,
                  child: Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[300],
                            minimumSize: Size(100, 50),
                            foregroundColor: Colors.black,
                          ),
                          child: Text("Back"),
                        ),
                      ),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formkey.currentState!.validate()) {
                              if (_formkeyforDate.currentState!.validate()) {
                                try {
                                  registerBooking(
                                    fullname: _nameController.text,
                                    phoneNumber: _phoneController.text,
                                    apartmentId: widget.apartmentId,
                                    startDate: _startDateController.text,
                                    endtDate: _endDateController.text,
                                  );
                                } catch (e) {
                                  return print("not sacces ");
                                }
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF4E45DC),
                            minimumSize: Size(200, 50),
                            foregroundColor: Colors.white,
                          ),
                          child: Text("Send Request"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildDateField(
  BuildContext context, {
  required TextEditingController controller,
  required String label,
  required IconData icon,
  required VoidCallback onTap,
  required bool isDark,
}) {
  return TextFormField(
    controller: controller,
    readOnly: true,
    onTap: onTap,
    style: TextStyle(color: isDark ? Colors.white : Colors.black),
    decoration: InputDecoration(
      fillColor: isDark ? Color.fromARGB(255, 0, 0, 0) : Color(0xFFE8E8E8),
      filled: true,
      labelText: label,

      labelStyle: TextStyle(color: isDark ? Colors.white : Colors.black),
      prefixIcon: Icon(icon, color: Theme.of(context).primaryColor),
      border: const OutlineInputBorder(
        borderSide: BorderSide(width: 0, color: Color(0xFF717171)),
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
      ),
      // تصميم متناسق مع التصميم الحديث
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10.0)),
        borderSide: BorderSide(color: Color(0xFF717171), width: 0),
      ),
      floatingLabelStyle: TextStyle(color: Theme.of(context).primaryColor),
    ),
  );
}
