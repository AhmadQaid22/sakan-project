import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan_project/moduls/Apertment.dart';
import 'package:sakan_project/screens/%D9%90ApartmentDetails.dart';

class Searchpage extends StatefulWidget {
  const Searchpage({super.key});

  @override
  State<Searchpage> createState() => _SearchpageState();
}

class _SearchpageState extends State<Searchpage> {
  final List<String> properties = ["All", "Villa", "Apartment", "pendHouse"];
  String selectedProperty = "All";

  final List<Apartment> aparts = [
    Apartment(
      id: "1",
      title: "laxuary appertment",
      imageUrl: "images/ap1.jpg",
      price: 1500,
      bedrooms: 2,
      bathrooms: 2,
      convertedArea: "Damascus",
      city: "mazzei",
      sqrt: 1200,
      rate: 4.5,
      taq: "Apartment",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern apartment offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
    Apartment(
      id: "1",
      title: "lModern villa family",
      imageUrl: "images/ap2.jpg",
      price: 1500,
      bedrooms: 2,
      bathrooms: 2,
      convertedArea: "Aleppo",
      city: "sakan alsham",
      sqrt: 1200,
      rate: 4.5,
      taq: "Villa",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern villa offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
    Apartment(
      id: "3",
      title: "PetHouse appertment",
      imageUrl: "images/ap3.jpg",
      price: 1500,
      bedrooms: 2,
      bathrooms: 2,
      convertedArea: "Homs",
      city: "albaath",
      sqrt: 1200,
      rate: 4.5,
      taq: "pendHouse",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern penthouse offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
  ];
  TextEditingController searchController = TextEditingController();

  String searchTitle = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // ✅ التعديل الرئيسي: استخدام SingleChildScrollView لتمرير المحتوى
        // وتغليف المحتوى بـ Column لترتيب العناصر عمودياً.
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(20),
                          bottomRight: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "find Properties",
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: 10),
                          SizedBox(
                            height: 50,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 5,
                                  child: Container(
                                    margin: EdgeInsets.only(right: 10),
                                    height: 50,
                                    // height: 50,
                                    // width: 10,
                                    // color: const Color.fromARGB(255, 255, 142, 142),
                                    child: TextFormField(
                                      controller: searchController,
                                      onChanged: (value) {
                                        setState(() {
                                          searchTitle = value;
                                        });
                                      },
                                      decoration: InputDecoration(
                                        filled: true,
                                        fillColor: const Color.fromARGB(
                                          255,
                                          236,
                                          236,
                                          236,
                                        ),
                                        border: OutlineInputBorder(
                                          borderSide: BorderSide.none,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(10),
                                          ),
                                        ),
                                        prefixIcon: Icon(
                                          MingCute.search_3_line,
                                          color: const Color.fromARGB(
                                            255,
                                            165,
                                            165,
                                            165,
                                          ),
                                        ),
                                        hintText: "Search",
                                        hintStyle: TextStyle(),
                                      ),
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black87,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(10),
                                      ),
                                    ),
                                    height: 50,
                                    // width: 50,
                                    child: IconButton(
                                      onPressed: () {},
                                      icon: Icon(
                                        MingCute.settings_6_line,
                                        color: const Color.fromARGB(
                                          255,
                                          230,
                                          230,
                                          230,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          SizedBox(
                            height: 50,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(5),
                              scrollDirection: Axis.horizontal,
                              itemCount: properties.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: const EdgeInsets.only(right: 10),
                                  // width: 100,
                                  decoration: const BoxDecoration(
                                    // color: Colors.white,
                                    borderRadius: BorderRadius.all(
                                      Radius.circular(10),
                                    ),
                                  ),
                                  child: ElevatedButton(
                                    style: ButtonStyle(
                                      elevation: WidgetStateProperty.all(0),
                                      backgroundColor: WidgetStatePropertyAll(
                                        selectedProperty == properties[index]
                                            ? Colors.deepPurpleAccent
                                            : const Color.fromARGB(
                                                255,
                                                244,
                                                244,
                                                244,
                                              ),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        selectedProperty = properties[index];
                                      });
                                    },
                                    child: Text(
                                      properties[index],
                                      style: const TextStyle(
                                        color: Colors.black,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: aparts.length,
                      itemBuilder: (context, index) {
                        var ap = aparts[index];
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PropertyDetailsScreen(apartment: ap),
                              ),
                            );
                          },
                          child: Container(
                            child:
                                selectedProperty == "All" &&
                                    (ap.title.contains(searchController.text) &&
                                        ap.title.toLowerCase().contains(
                                          searchController.text.toLowerCase(),
                                        ) ||
                                        ap.convertedArea.toLowerCase().contains(
                                          searchController.text.toLowerCase(),
                                        )) || (selectedProperty == ap.taq && (ap.title.contains(searchController.text) &&
                                        ap.title.toLowerCase().contains(
                                          searchController.text.toLowerCase(),
                                        ) ||
                                        ap.convertedArea.toLowerCase().contains(
                                          searchController.text.toLowerCase(),
                                        ))
                                        )
                                ? Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(10),
                                    margin: const EdgeInsets.only(bottom: 15),
                                    // height: 360, // ارتفاع البطاقة، يمكنك ضبطه
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(15),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.2),
                                          spreadRadius: 1,
                                          blurRadius: 5,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                          height: 230,
                                          child: Stack(
                                            children: [
                                              Container(
                                                clipBehavior: Clip.antiAlias,
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(10),
                                                      ),
                                                  // border: Border.all(),
                                                ),
                                                child: Image.asset(
                                                  ap.imageUrl,
                                                  width: double.infinity,
                                                  height: 230,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                              Positioned(
                                                top: 5,
                                                left: 5,
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: 0,
                                                    horizontal: 10,
                                                  ),
                                                  height: 25,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        Colors.deepPurpleAccent,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                          Radius.circular(20),
                                                        ),
                                                  ),
                                                  child: Text(
                                                    "FEATURED",
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                right: 5,
                                                bottom: 5,
                                                child: Container(
                                                  alignment: Alignment.center,
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: 0,
                                                    horizontal: 10,
                                                  ),
                                                  height: 25,
                                                  decoration: BoxDecoration(
                                                    color: const Color.fromARGB(
                                                      123,
                                                      253,
                                                      253,
                                                      253,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.all(
                                                          Radius.circular(10),
                                                        ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        MingCute.star_fill,
                                                        color:
                                                            Colors.yellowAccent,
                                                        size: 15,
                                                      ),
                                                      SizedBox(width: 5),
                                                      Text(
                                                        "${ap.rate}",
                                                        style: TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 5),
                                        Text(
                                          ap.title,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Icon(
                                              MingCute.location_line,
                                              size: 12,
                                              color: Colors.black54,
                                            ),
                                            SizedBox(width: 5),
                                            Text(
                                              "${ap.convertedArea}, ${ap.city}",
                                              style: TextStyle(
                                                color: Colors.black54,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 20),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  MingCute.bed_2_line,
                                                  size: 15,
                                                  color: Colors.black54,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  "${ap.bedrooms}",
                                                  style: TextStyle(
                                                    color: Colors.black54,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  MingCute.bath_line,
                                                  size: 15,
                                                  color: Colors.black54,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  "${ap.bathrooms}",
                                                  style: TextStyle(
                                                    color: Colors.black54,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.square_foot_outlined,
                                                  size: 15,
                                                  color: Colors.black54,
                                                ),
                                                SizedBox(width: 5),
                                                Text(
                                                  "${ap.sqrt} sqrt",
                                                  style: TextStyle(
                                                    color: Colors.black54,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                        Divider(
                                          color: const Color.fromARGB(
                                            255,
                                            208,
                                            208,
                                            208,
                                          ),
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text.rich(
                                              TextSpan(
                                                text: "\$${ap.price} ",
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w600,
                                                  color:
                                                      Colors.deepPurpleAccent,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: "/mo",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              height: 30,
                                              child: ElevatedButton(
                                                style: ButtonStyle(
                                                  shape:
                                                      const WidgetStatePropertyAll(
                                                        RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.all(
                                                                Radius.circular(
                                                                  10,
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                  elevation:
                                                      const WidgetStatePropertyAll(
                                                        0,
                                                      ),
                                                  backgroundColor:
                                                      const WidgetStatePropertyAll(
                                                        Color.fromARGB(
                                                          255,
                                                          0,
                                                          0,
                                                          0,
                                                        ),
                                                      ),
                                                ),
                                                onPressed: () {},
                                                child: const Text(
                                                  "Details",
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                : Container(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PropertySearchDelegate extends SearchDelegate {
  // تخصيص نص التلميح في شريط البحث
  @override
  String? get searchFieldLabel => 'Search properties...';

  final List<Apartment> aparts = [
    Apartment(
      id: "1",
      title: "laxuary appertment",
      imageUrl: "images/ap1.jpg",
      price: 1500,
      bedrooms: 2,
      bathrooms: 2,
      convertedArea: "Damascus",
      city: "mazzei",
      sqrt: 1200,
      rate: 4.5,
      taq: "Apartment",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern apartment offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
    Apartment(
      id: "1",
      title: "lModern villa family",
      imageUrl: "images/ap2.jpg",
      price: 1500,
      bedrooms: 2,
      bathrooms: 2,
      convertedArea: "Aleppo",
      city: "sakan alsham",
      sqrt: 1200,
      rate: 4.5,
      taq: "Villa",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern villa offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
    Apartment(
      id: "3",
      title: "PetHouse appertment",
      imageUrl: "images/ap3.jpg",
      price: 1500,
      bedrooms: 2,
      bathrooms: 2,
      convertedArea: "Homs",
      city: "albaath",
      sqrt: 1200,
      rate: 4.5,
      taq: "pendHouse",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern penthouse offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
  ];

  // 1. بناء الأزرار الجانبية (يمين شريط البحث) - غالباً زر المسح
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = ''; // مسح النص
            // showSuggestions(context); // اختياري: لإعادة إظهار الاقتراحات
          },
        ),
    ];
  }

  // 2. بناء الزر القائد (يسار شريط البحث) - زر الرجوع
  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null); // إغلاق البحث والعودة
      },
    );
  }

  // 3. بناء النتائج النهائية (عند الضغط على Enter)
  @override
  Widget buildResults(BuildContext context) {
    // هنا نستخدم نفس منطق الاقتراحات للعرض، أو يمكن عرض تصميم مختلف
    return _buildList(query);
  }

  // 4. بناء الاقتراحات (تظهر أثناء الكتابة فورياً)
  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList(query);
  }

  // دالة مساعدة لبناء القائمة حتى لا نكرر الكود في Results و Suggestions
  Widget _buildList(String searchQuery) {
    // تصفية القائمة بناءً على البحث
    final List<Apartment> results = searchQuery.isEmpty
        ? aparts // إذا كان البحث فارغاً، اعرض كل شيء (أو يمكنك عرض "آخر عمليات البحث")
        : aparts.where((property) {
            return property.title.toLowerCase().contains(
                  searchQuery.toLowerCase(),
                ) ||
                property.convertedArea.toLowerCase().contains(
                  searchQuery.toLowerCase(),
                );
          }).toList();

    if (results.isEmpty) {
      return Center(
        child: Text(
          "No results found for '$searchQuery'",
          style: const TextStyle(color: Colors.grey, fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final property = results[index];
        return ListTile(
          leading: const Icon(Icons.home, color: Colors.blue),
          title: RichText(
            text: TextSpan(
              text: property.title.substring(
                0,
                property.title.toLowerCase().indexOf(searchQuery.toLowerCase()),
              ),
              style: const TextStyle(color: Colors.black),
              children: [
                // تمييز النص المبحوث عنه بالخط العريض (Bold)
                TextSpan(
                  text: property.title.substring(
                    property.title.toLowerCase().indexOf(
                      searchQuery.toLowerCase(),
                    ),
                    property.title.toLowerCase().indexOf(
                          searchQuery.toLowerCase(),
                        ) +
                        searchQuery.length,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                TextSpan(
                  text: property.title.substring(
                    property.title.toLowerCase().indexOf(
                          searchQuery.toLowerCase(),
                        ) +
                        searchQuery.length,
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
              ],
            ),
          ),
          subtitle: Text(property.convertedArea),
          trailing: Text("\$${property.price.toInt()}"),
          onTap: () {
            // عند اختيار عنصر
            close(context, null); // إغلاق البحث
            // الانتقال لصفحة التفاصيل مثلاً
            print("Selected: ${property.title}");
          },
        );
      },
    );
  }
}
