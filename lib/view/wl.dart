// الكلاس المسؤول عن عرض النص التتابعي لكل شريحة

import 'package:flutter/material.dart';
import 'package:sakan/auth/loginPage.dart';
import 'package:sakan/auth/registerPage.dart';

// 1. نموذج البيانات
class OnboardingItem {
  final int id;
  final String title;
  final String description;

  OnboardingItem({
    required this.id,
    required this.title,
    required this.description,
  });
}

// 2. قائمة البيانات التي سيتم عرضها
final List<OnboardingItem> onboardingData = [
  OnboardingItem(
    id: 1,
    title: "Your All-In-One Real Estate Platform",
    description:
        "Skip the endless searching. Browse thousands of residential and investment properties with smart filtering tailored to your unique needs.",
  ),
  OnboardingItem(
    id: 2,
    title: "Explore Every Corner, Right from Your Couch",
    description:
        "Experience properties with high-definition 360° virtual tours. All prices, details, and documents are available with full transparency.",
  ),
  OnboardingItem(
    id: 3,
    title: "The First Step Towards Your Dream Home",
    description:
        "Connect with certified real estate experts for free consultations, and use our mortgage calculator to start your journey with confidence.",
  ),
];

// 3. الواجهة الرئيسية
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  // مفاتيح فريدة لكل صفحة للتحكم في حالة الانتقال التتابعي
  final List<GlobalKey<_SequentialTextState>> _pageKeys = List.generate(
    onboardingData.length,
    (_) => GlobalKey<_SequentialTextState>(),
  );

  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    // تفعيل أول تأثير انتقال عند بدء التشغيل
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pageKeys[0].currentState?._startTransition(isInitial: true);
    });

    _pageController.addListener(() {
      int nextPageIndex = _pageController.page!.round();
      if (nextPageIndex != _currentPageIndex) {
        setState(() {
          _currentPageIndex = nextPageIndex;
        });
        // عند الانتقال لصفحة جديدة، قم بتفعيل تأثير الظهور التتابعي
        _pageKeys[nextPageIndex].currentState?._startTransition();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // عارض الصفحات (ViewPager)
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('images/welcomeback.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          PageView.builder(
            controller: _pageController,
            itemCount: onboardingData.length,
            itemBuilder: (context, index) {
              return SequentialText(
                key: _pageKeys[index], // مفتاح فريد
                item: onboardingData[index],
                isCurrentPage: index == _currentPageIndex,
              );
            },
          ),

          // مؤشرات الصفحات وزر Go
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: List.generate(onboardingData.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 8),
                      height: 4,
                      width: index == _currentPageIndex ? 24 : 8,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
                // زر Go/Skip
                _buildGoButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoButton() {
    return GestureDetector(
      onTap: () {
        if (_currentPageIndex < onboardingData.length - 1) {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
          );
        } else {
          // هنا تنتقل لشاشة تسجيل الدخول
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const LoginScreen(),
            ),
          );
        }
      },
      child: Container(
        width: 55,
        height: 55,
        decoration: BoxDecoration(
          color: const Color(0xFFFCD34D), // اللون الأصفر
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _currentPageIndex == onboardingData.length - 1 ? 'Go' : 'Next',
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}

class SequentialText extends StatefulWidget {
  final OnboardingItem item;
  final bool isCurrentPage;

  const SequentialText({
    super.key,
    required this.item,
    required this.isCurrentPage,
  });

  @override
  State<SequentialText> createState() => _SequentialTextState();
}

class _SequentialTextState extends State<SequentialText> {
  // المتغيرات التي تتحكم في عرض الكلمات
  List<String> _sequentialWords = [];
  List<double> _wordOpacities = [];

  // دالة لتجميع النصوص في قائمة واحدة مع الاحتفاظ بفواصل الأسطر الهامة
  void _prepareWords() {
    List<String> combinedWords = [];

    // 1. إضافة كلمات العنوان
    combinedWords.addAll(
      widget.item.title.split(RegExp(r'\s+')).where((w) => w.isNotEmpty),
    );
    // 2. فاصل سري لتمييز نهاية العنوان وبدء الوصف
    combinedWords.add('___TITLE_END___');
    // 3. إضافة كلمات الوصف
    combinedWords.addAll(
      widget.item.description.split(RegExp(r'\s+')).where((w) => w.isNotEmpty),
    );

    _sequentialWords = combinedWords;
    // يجب أن تكون الشفافيات جميعها 0.0 في البداية
    _wordOpacities = List.filled(_sequentialWords.length, 0.0);
  }

  @override
  void initState() {
    super.initState();
    _prepareWords();
  }

  // الدالة التي تشغل تأثير الظهور التتابعي (يتم استدعاؤها من PageView)
  void _startTransition({bool isInitial = false}) async {
    // أعد التعيين والتجهيز قبل البدء
    if (!isInitial) {
      setState(() {
        _wordOpacities = List.filled(_sequentialWords.length, 0.0);
      });
      // انتظر قليلاً لضمان أن AnimatedOpacity قد تم إعادة ضبطها
      await Future.delayed(const Duration(milliseconds: 50));
    }

    // بدء إظهار الكلمات بالتتابع
    for (int i = 0; i < _sequentialWords.length; i++) {
      if (!mounted) return;

      // تجاوز الفاصل السري
      if (_sequentialWords[i] == '___TITLE_END___') {
        continue;
      }

      setState(() {
        _wordOpacities[i] = 1.0; // اجعل الكلمة مرئية
      });
      await Future.delayed(const Duration(milliseconds: 80)); // سرعة الظهور
    }
  }

  @override
  Widget build(BuildContext context) {
    // تصميم الشريحة، مشابه لتصميم الصورة التي أرسلتها
    return Container(
      padding: const EdgeInsets.only(top: 80, bottom: 150, left: 24, right: 24),
      // decoration: BoxDecoration(image: DecorationImage(
      //   image: const AssetImage('images/welcomeback.png'),
      //   fit: BoxFit.cover,
      //   colorFilter: ColorFilter.mode(
      //     Colors.black.withOpacity(0.6),
      //     BlendMode.darken,
      //   ),
      // )),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // العنوان الرئيسي للتطبيق (Orelax / Oralex)
          const Spacer(),
          // منطقة عرض العنوان والوصف (يتم بناؤها تتابعياً)
          ..._buildTextWidgets(),
        ],
      ),
    );
  }

  // بناء الـ Widgets للعنوان والوصف
  List<Widget> _buildTextWidgets() {
    List<Widget> titleWidgets = [];
    List<Widget> descriptionWidgets = [];
    bool isTitle = true;

    for (int i = 0; i < _sequentialWords.length; i++) {
      String word = _sequentialWords[i];

      if (word == '___TITLE_END___') {
        isTitle = false;
        continue;
      }

      // بناء الكلمة المتحركة
      Widget animatedWord = _buildAnimatedWord(word, i, isTitle);

      if (isTitle) {
        titleWidgets.add(animatedWord);
      } else {
        descriptionWidgets.add(animatedWord);
      }
    }

    // تجميع العنوان والوصف
    return [
      // 1. العنوان (خط كبير وبارز)
      Wrap(
        alignment: WrapAlignment.start,
        spacing: 8.0,
        children: titleWidgets,
      ),
      const SizedBox(height: 40), // فاصل بين العنوان والوصف
      // 2. الوصف (خط أصغر وأقل بروزاً)
      Wrap(
        alignment: WrapAlignment.start,
        spacing: 6.0,
        children: descriptionWidgets,
      ),
    ];
  }

  // دالة مساعدة لبناء كلمة واحدة مع تأثير الشفافية
  Widget _buildAnimatedWord(String word, int index, bool isTitle) {
    return AnimatedOpacity(
      opacity: _wordOpacities.length > index ? _wordOpacities[index] : 0.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeIn,
      child: Padding(
        padding: const EdgeInsets.only(right: 2.0),
        child: Text(
          '$word ', // إضافة مسافة بعد الكلمة
          style: isTitle
              ? const TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w300,
                  height: 1.1,
                  color: Colors.white,
                ) // نمط العنوان
              : const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ), // نمط الوصف
          textAlign: TextAlign.start,
        ),
      ),
    );
  }
}
