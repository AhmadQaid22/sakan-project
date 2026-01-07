import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

class Propertypage extends StatefulWidget {
  const Propertypage({super.key});

  @override
  State<Propertypage> createState() => _PropertypageState();
}

class _PropertypageState extends State<Propertypage> {
  final List<Map<String, dynamic>> properties = [
    {
      'price': r'$250,000',
      'addressLine1': 'Harry koingsbergstr...',
      'addressLine2': '1063 AG Guillaume Briard',
      'livingArea': '29 m²',
      'rooms': '2',
      'author': 'by withwaleedsabir',
      'isPrimePick': true,
      'imagePath': 'images/ap1.jpg', // افترض وجود هذه الصور
      'overlayColor': const Color(0xFF3B3B4F), // لون الخلفية الداكن
    },
    {
      'price': r'$450,000',
      'addressLine1': 'Liam von Hohenberg...',
      'addressLine2': '2045 AG Lucien Moreau',
      'livingArea': '40 m²',
      'rooms': '4',
      'author': 'by pixenbytayyub',
      'isPrimePick': false,
      'imagePath': 'images/ap3.jpg', // افترض وجود هذه الصور
      'overlayColor': const Color(0xFF6A6A50), // لون الخلفية الزيتوني
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0), // خلفية رمادية فاتحة
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SizedBox(
            height: 350,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: properties.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.only(right: 20),
                  child: PropertyCard(data: properties[index]),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class PropertyCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const PropertyCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final String imagePath = data['imagePath'] ?? 'images/ap1.jpg';

    return SizedBox(
      width: 300,
      height: 350,
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(20),
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.black.withOpacity(0.15),
      //       offset: const Offset(8, 8),
      //       blurRadius: 15,
      //     ),
      //     BoxShadow(
      //       color: Colors.white.withOpacity(0.7),
      //       offset: const Offset(-5, -5),
      //       blurRadius: 10,
      //     ),
      //   ],
      // ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            FutureBuilder(
              future: getDominantColor(imagePath),
              builder: (context, snapshot) {
                Color overlayColor = snapshot.data ?? Color(0xff000000);
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    gradient: LinearGradient(
                      end: Alignment.bottomCenter,
                      begin: Alignment.center,
                      colors: [
                        const Color.fromARGB(0, 0, 0, 0),
                        overlayColor.withOpacity(0.8),
                        overlayColor,
                        overlayColor,
                      ],
                    ),
                  ),
                );
              },
            ),
            Container(
              padding: EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: Text(
                      "Prime",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data['price'],
                        style: TextStyle(color: Colors.white, fontSize: 25),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['addressLine1'],
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                data['addressLine2'],
                                style: TextStyle(
                                  color: const Color.fromARGB(
                                    255,
                                    163,
                                    163,
                                    163,
                                  ),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "${data['livingArea']}\nliving",
                            style: TextStyle(
                              color: const Color.fromARGB(255, 255, 255, 255),
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Container(
                            height: 30,
                            width: 1,
                            color: const Color.fromARGB(255, 179, 179, 179),
                          ),
                          Text(
                            "${data['rooms']}\nrooms",
                            style: TextStyle(
                              color: const Color.fromARGB(255, 255, 255, 255),
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                      Divider(color: const Color.fromARGB(135, 183, 183, 183),),
                      Text("By : ${data['author']}" ,style: TextStyle(
                                  color: const Color.fromARGB(
                                    255,
                                    163,
                                    163,
                                    163,
                                  ),
                                  fontSize: 12,
                                ),),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // محتوى التفاصيل السفلي المنفصل
  Widget _buildDetailsContent(Color overlayColor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'List: ${data['price']}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _buildDetailItem(data['livingArea'], 'Living'),
            _buildDetailItem(data['rooms'], 'Rooms'),
          ],
        ),
      ],
    );
  }

  // ... (ويدجت _buildDetailItem كما في الرد السابق) ...
  Widget _buildDetailItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
        ),
      ],
    );
  }

  Future<Color> getDominantColor(String imagePath) async {
    // لاستخدام Image.asset، يجب توفير AssetImage
    final ImageProvider imageProvider = AssetImage(imagePath);

    try {
      final PaletteGenerator paletteGenerator =
          await PaletteGenerator.fromImageProvider(
            imageProvider,
            maximumColorCount: 100, // عدد البكسلات التي سيتم تحليلها
          );

      // محاولة الحصول على لون معتم وغير مشبع (Dark Muted Color)
      // إذا لم يتوفر، نستخدم اللون الغالب (Dominant Color)
      // وإذا لم يتوفر أي شيء، نرجع إلى لون افتراضي داكن
      return paletteGenerator.darkMutedColor?.color ??
          paletteGenerator.dominantColor?.color ??
          const Color(0xFF3B3B4F); // لون افتراضي
    } catch (e) {
      // في حالة فشل التحميل أو التحليل، نرجع إلى اللون الافتراضي
      return const Color(0xFF3B3B4F);
    }
  }
}
