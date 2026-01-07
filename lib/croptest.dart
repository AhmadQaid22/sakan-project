import 'package:flutter/material.dart';


class DropdownShowcase extends StatelessWidget {
  const DropdownShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> tools = ["Figma", "Photoshop", "Illustrator", "In design"];

    return SingleChildScrollView(
      child: Column(
        children: [
          const Text("Different Dropdowns", 
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87)
          ),
          const SizedBox(height: 40),
          
          // الصف الأول
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الشكل 1: منفصل، بنفسجي
              Expanded(
                child: CustomDropdown(
                  label: "Tools",
                  selectedItem: "Photoshop",
                  items: tools,
                  accentColor: const Color(0xFF6C63FF),
                  style: DropdownStyle.detached,
                ),
              ),
              const SizedBox(width: 20),
              // الشكل 2: منفصل، أسود
              Expanded(
                child: CustomDropdown(
                  label: "Tools",
                  selectedItem: "Photoshop",
                  items: tools,
                  accentColor: Colors.black,
                  style: DropdownStyle.detached,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 40),

          // الصف الثاني
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // الشكل 3: منفصل، بنفسجي، مع شارة
              Expanded(
                child: CustomDropdown(
                  label: "Tools",
                  selectedItem: "Photoshop",
                  items: tools,
                  accentColor: const Color(0xFF6C63FF),
                  style: DropdownStyle.detached,
                  showBadge: true,
                ),
              ),
              const SizedBox(width: 20),
              // الشكل 4: متصل (Attached)
              Expanded(
                child: CustomDropdown(
                  label: "Tools",
                  selectedItem: "Photoshop",
                  items: tools,
                  accentColor: const Color(0xFF6C63FF),
                  style: DropdownStyle.attached,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}






















enum DropdownStyle { attached, detached }

class CustomDropdown extends StatelessWidget {
  final String label; // النص العائم (Tools)
  final String selectedItem; // العنصر المختار حالياً
  final List<String> items; // قائمة العناصر
  final Color accentColor; // اللون الأساسي (البنفسجي أو الأسود)
  final DropdownStyle style; // شكل القائمة
  final bool showBadge; // إظهار الشارة (1-4)
  final bool isOpen; // لمحاكاة حالة الفتح

  const CustomDropdown({
    super.key,
    required this.label,
    required this.selectedItem,
    required this.items,
    this.accentColor = const Color(0xFF6C63FF), // اللون البنفسجي الافتراضي
    this.style = DropdownStyle.detached,
    this.showBadge = false,
    this.isOpen = true, // جعلناها مفتوحة افتراضياً للعرض
  });

  @override
  Widget build(BuildContext context) {
    // تحديد نصف قطر الحواف بناءً على الستايل
    final double radius = 16.0;
    
    // إذا كان متصلاً، الحواف السفلية للرأس والعلوية للقائمة تكون صفر
    final BorderRadius headerRadius = style == DropdownStyle.attached && isOpen
        ? BorderRadius.vertical(top: Radius.circular(radius))
        : BorderRadius.circular(radius);

    final BorderRadius listRadius = style == DropdownStyle.attached
        ? BorderRadius.vertical(bottom: Radius.circular(radius))
        : BorderRadius.circular(radius);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- 1. رأس القائمة (Input Field) ---
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: headerRadius,
                border: Border.all(
                  // إذا كانت متصلة نستخدم اللون الملون، وإلا رمادي خفيف
                  color: style == DropdownStyle.attached ? accentColor : Colors.grey.shade300,
                  width: 1.5,
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedItem,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  Icon(
                    isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.black87,
                  ),
                ],
              ),
            ),
            // النص العائم (Label)
            Positioned(
              left: 12,
              top: -10, // رفعه للأعلى ليقطع الحدود
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                color: Colors.white, // خلفية بيضاء لتغطية الخط
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
          ],
        ),

        // مسافة صغيرة إذا كان النوع منفصل (Detached)
        if (style == DropdownStyle.detached && isOpen) const SizedBox(height: 8),

        // --- 2. جسم القائمة (The List) ---
        if (isOpen)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: listRadius,
              // الحدود فقط إذا كان متصلاً لإكمال الشكل
              border: style == DropdownStyle.attached
                  ? Border(
                      left: BorderSide(color: accentColor, width: 1.5),
                      right: BorderSide(color: accentColor, width: 1.5),
                      bottom: BorderSide(color: accentColor, width: 1.5),
                    )
                  : null,
              // الظل فقط إذا كان منفصلاً
              boxShadow: style == DropdownStyle.detached
                  ? [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // قائمة العناصر
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: items.map((item) {
                      final isSelected = item == selectedItem;
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        color: isSelected
                            ? accentColor.withOpacity(0.08) // خلفية شفافة للعنصر المختار
                            : Colors.transparent,
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                
                // شريط التمرير المخصص (Visual Scrollbar)
                Padding(
                  padding: const EdgeInsets.only(top: 12, right: 6, bottom: 12),
                  child: Column(
                    children: [
                      // الشارة "1-4"
                      if (showBadge)
                        Container(
                          margin: const EdgeInsets.only(bottom: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            "1-4",
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      // الشريط نفسه
                      Container(
                        width: 4,
                        height: 40,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
      ],
    );
  }
}