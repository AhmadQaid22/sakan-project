import 'package:flutter/material.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:sakan_project/screens/bookingsPage.dart';
import 'package:sakan_project/screens/homePageScreen.dart';
import 'package:sakan_project/screens/profilePage.dart';
import 'package:sakan_project/screens/searchPage.dart';


class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationExampleState();
}

class _NavigationExampleState extends State<NavigationScreen> {
  int currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        bottomNavigationBar: NavigationBar(
          backgroundColor: Colors.grey[100],
          onDestinationSelected: (int index) {
            setState(() {
              currentPageIndex = index;
            });
          },
          indicatorColor: Colors.amber,
          selectedIndex: currentPageIndex,
          destinations: const <Widget>[
            NavigationDestination(
              selectedIcon: Icon(MingCute.home_3_fill),
              icon: Icon(MingCute.home_3_line),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Badge(child: Icon(MingCute.search_3_line)),
               selectedIcon: Badge(
                child: Icon(MingCute.search_3_fill),
              ),
              label: 'search',
            ),
            NavigationDestination(
              icon: Badge(label: Text('2'), child: Icon(MingCute.calendar_2_line)),
               selectedIcon: Badge(
                label: Text('2'),
                child: Icon(MingCute.calendar_2_fill),
              ),
              label: 'bookings',
            ),
             NavigationDestination(
              icon: Badge(label: Text('2'), child: Icon(MingCute.user_2_line)),
              selectedIcon: Badge(
                label: Text('2'),
                child: Icon(MingCute.user_2_fill),
              ),
              label: 'profile',
            ),
          ],
        ),
        body: <Widget>[
          /// Home page
         Homepagescreen(),
         Searchpage(),
         Bookingspage(),
         Profilepage()
      
          /// Messages page
         
        ][currentPageIndex],
      ),
    );
  }
}