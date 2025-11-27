import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan_project/moduls/Apertment.dart';
import 'package:sakan_project/screens/%D9%90ApartmentDetails.dart';

class Homepagescreen extends StatefulWidget {
  const Homepagescreen({super.key});

  @override
  State<Homepagescreen> createState() => _HomepagescreenState();
}

class _HomepagescreenState extends State<Homepagescreen> {
  final List<String> properties = ["All", "Villa", "Apartment", "petHouse"];
  String selectedSpec = "All";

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
      att: ["balcony", "garden", "swimming pool", "sap", "Wifi"],
      description:
          "Experience luxury living at its finest. This modern apartment offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
    Apartment(
      id: "2",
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
      taq: "petHouse",
      att: ["balcony", "garden", "swimming pool"],
      description:
          "Experience luxury living at its finest. This modern apartment offers stunning views of the city skyline and state-of-the-art amenities...",
    ),
  ];
  bool isLoading = false;

  // Future<List<String>> _preloadImages() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //   final List<String> imagePaths = aparts.map((ap) => ap.imageUrl).toList();
  //   for (String path in imagePaths) {
  //     await precacheImage(AssetImage(path), context);
  //   }
  //   setState(() {
  //     isLoading = false;
  //   });
  //   return imagePaths;
  // }

  // @override
  // void initState() {
  //   // _preloadImages();
  //   super.initState();
  // }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: isLoading
              ? Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  // color: Colors.amber,
                                  child: Row(
                                    children: [
                                      const Icon(
                                        MingCute.location_line,
                                        size: 15,
                                        color: Colors.grey,
                                      ),
                                      const SizedBox(width: 10),
                                      const Text(
                                        "mazzei , Damascus",
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                                const Text(
                                  "Al Anwar Estate",
                                  style: TextStyle(
                                    fontSize: 25,
                                    color: Color.fromARGB(255, 34, 101, 219),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              alignment: Alignment.center,
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                border: Border.all(width: 1),
                                borderRadius: BorderRadius.all(
                                  Radius.circular(50),
                                ),
                              ),
                              child: Stack(
                                children: [
                                  IconButton(
                                    onPressed: () {},
                                    icon: const Icon(
                                      MingCute.notification_line,
                                    ),
                                  ),
                                  Positioned(
                                    right: 10,
                                    top: 10,
                                    child: Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 0.5,
                                        ),
                                        color: Color.fromARGB(255, 255, 32, 32),
                                        borderRadius: BorderRadius.all(
                                          Radius.circular(50),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(color: Colors.grey),
                      Container(
                        // color: Colors.redAccent,
                        padding: const EdgeInsets.all(16),
                        child: Container(
                          clipBehavior: Clip.antiAlias,
                          decoration: const BoxDecoration(
                            // color: Colors.black,
                            // border: Border.all(),
                            borderRadius: BorderRadius.all(Radius.circular(15)),
                          ),
                          height: 200,
                          child: Stack(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.blueGrey,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: Container(
                                      decoration: const BoxDecoration(
                                        color: Colors.blueGrey,
                                        image: DecorationImage(
                                          image: AssetImage(
                                            "images/homeWelcome.jpg",
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Opacity(
                                opacity: 0.5,
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.black,
                                    backgroundBlendMode: BlendMode.colorBurn,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Find Your Dream\nHome today",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 26,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    // SizedBox(height: 5,),
                                    const Text(
                                      "Search among thousands of properties\navailable for you",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    MaterialButton(
                                      color: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadiusGeometry.all(
                                          const Radius.circular(10),
                                        ),
                                      ),
                                      onPressed: () {},
                                      child: const Text("start searching"),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Property Type",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 50,
                              // ✅ تم حذف Expanded غير الضرورية من هنا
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
                                        shape: const WidgetStatePropertyAll(
                                          RoundedRectangleBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(10),
                                            ),
                                          ),
                                        ),
                                        elevation: const WidgetStatePropertyAll(
                                          0,
                                        ),
                                        backgroundColor:
                                            const WidgetStatePropertyAll(
                                              Colors.white,
                                            ),
                                      ),
                                      onPressed: () {
                                        if (kDebugMode) {
                                          print(properties[index]);
                                          setState(() {
                                            selectedSpec = properties[index];
                                          });
                                        }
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
                      SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Featured Listings", // العنوان الجديد
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // 🌟 الليستا العمودية التي تعرض العقارات
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: aparts
                                  .length,
                              itemBuilder: (context, index) {
                                var ap = aparts[index];
                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            PropertyDetailsScreen(
                                              apartment: ap,
                                            ),
                                      ),
                                    );
                                  },
                                  child: Container(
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
                                                          color: Colors.white,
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
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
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
                                                  MainAxisAlignment
                                                      .spaceBetween,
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
                                                      Icons
                                                          .square_foot_outlined,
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
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text.rich(
                                                  TextSpan(
                                                    text: "\$${ap.price} ",
                                                    style: TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Colors
                                                          .deepPurpleAccent,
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
                                                      shape: const WidgetStatePropertyAll(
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
                                      ],
                                    ),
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
      ),
    );
  }
}
