import 'package:flutter/material.dart';

class Item {
  final int id;
  final String title;
  final String description;

  Item({required this.id, required this.title, required this.description});
}

class Welcomeview extends StatefulWidget {
  const Welcomeview({super.key});

  @override
  State<Welcomeview> createState() => _WelcomeviewState();
}

class _WelcomeviewState extends State<Welcomeview> {
  final List<Item> _currentItems = [
    Item(
      id: 0,
      title: "Your All-In-One Real Estate Platform",
      description:
          "Skip the endless searching. Browse thousands of residential and investment properties with smart filtering tailored to your unique needs.",
    ),
  ];
  final List<Item> _newItems = [
    Item(
      id: 1,
      title: "منصة متكاملة",
      description: "ابحث عن منزل الأحلام بسهولة ويسر.",
    ),
    Item(
      id: 2,
      title: "استعراض افتراضي",
      description: "جولات 360 درجة عالية الدقة.",
    ),
  ];

  // المتغيرات التي تتحكم في العرض والتأثير
  final String _currentDisplayText = "هذا هو النص الأصلي الذي سيختفي.";
  List<String> _replacementWords = [];
  List<double> _wordOpacities = [];
  bool _isShowingOriginal = true;

  // دمج النصوص من قائمة الـ Objects
  String _combineItemsToText(List<Item> items) {
    return items
        .map((item) => "${item.title}: ${item.description}")
        .join('\n ');
  }

  // 2. دالة إعداد النص البديل (الجديد)
  void _prepareReplacementText() {
    // دمج نصوص الـ Objects الجديدة
    String combinedText = _combineItemsToText(_newItems);

    // تقسيم النص المدمج إلى كلمات
    _replacementWords = combinedText
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();

    // إعادة تعيين الشفافية لتكون كلها مخفية (0.0)
    _wordOpacities = List.filled(_replacementWords.length, 0.0);
  }

  // 3. الدالة التي تشغل تأثير الانتقال التتابعي
  void _startTransition() async {
    // 3.1 إعداد النص الجديد
    _prepareReplacementText();

    setState(() {
      _isShowingOriginal = false; // بدء إخفاء النص الأصلي عبر AnimatedSwitcher
    });

    // 3.2 الانتظار قليلاً للسماح للنص الأصلي بالاختفاء
    await Future.delayed(const Duration(milliseconds: 250));

    // 3.3 بدء إظهار الكلمات الجديدة بالتتابع
    for (int i = 0; i < _replacementWords.length; i++) {
      if (!mounted) return;
      setState(() {
        _wordOpacities[i] = 1.0; // اجعل الكلمة مرئية
      });
      // يمكن تعديل التأخير هنا: 80ms يعطي سرعة جيدة
      await Future.delayed(const Duration(milliseconds: 80));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/welcomeback.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            alignment: Alignment.bottomCenter,
            child: SizedBox(
              height: 500,
              child: Column(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder:
                        (Widget child, Animation<double> animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: child,
                          );
                        },
                    child: Column(
                            key: ValueKey<bool>(_isShowingOriginal),
                            children: [
                              // Wrap لعرض الكلمات بشكل منظم (كسر الأسطر تلقائيًا)
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 4.0, // مسافة أفقية بين الكلمات
                                runSpacing: 8.0, // مسافة عمودية بين الأسطر
                                children: _buildReplacementTextWidgets(),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildReplacementTextWidgets() {
    List<Widget> wordWidgets = [];

    for (int i = 0; i < _replacementWords.length; i++) {
      String word = _replacementWords[i];

      // هنا نحدد لون ونمط النص الذي نريده للنص الجديد
      wordWidgets.add(
        AnimatedOpacity(
          opacity: _wordOpacities.length > i ? _wordOpacities[i] : 0.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeIn,
          child: Padding(
            padding: const EdgeInsets.only(right: 2.0),
            child: Text(
              word,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return wordWidgets;
  }
}
