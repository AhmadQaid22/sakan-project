import 'package:flutter/material.dart';

class UserTypeDropdown extends StatelessWidget {
  final String? selectedType;
  final ValueChanged<String?> onChanged;
  final Color fillColor;
  final Color primaryColor;

  const UserTypeDropdown({
    Key? key,
    required this.selectedType,
    required this.onChanged,
    required this.fillColor,
    required this.primaryColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          hintText: "اختر نوع الحساب",
          hintStyle: TextStyle(color: Colors.grey[500]),
          prefixIcon: Icon(Icons.group, color: Colors.grey[500]),
          border: InputBorder.none,
        ),
        value: selectedType,
        isExpanded: true,
        icon: Icon(Icons.arrow_drop_down, color: primaryColor), // استخدام اللون الأساسي للأيقونة
        style: const TextStyle(color: Colors.black, fontSize: 16),
        items: const [
          DropdownMenuItem(
            value: 'Renter',
            child: Text('مستأجر (Renter)'),
          ),
          DropdownMenuItem(
            value: 'Owner',
            child: Text('مالك (Owner)'),
          ),
        ],
        onChanged: onChanged,
        validator: (value) => value == null ? 'الرجاء اختيار نوع الحساب' : null,
      ),
    );
  }
}