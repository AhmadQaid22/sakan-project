import 'package:flutter/material.dart';
import 'package:sakan/core/authCheckScreen.dart';
import 'package:sakan/notifactionDemo.dart';
import 'package:sakan/providers/notifacationProvider.dart';
import 'package:sakan/providers/themeController.dart';
import 'package:get_storage/get_storage.dart';


final themeController = ThemeController();
void main()  async{
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  await NotificationService().initNotification();
  runApp( MyApp());
}
class MyApp extends StatelessWidget {
   MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: themeController, builder: (context, child) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sakan',
        themeMode: themeController.themeMode,
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.amber,
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.amber,
        ),
        home: AuthCheckerScreen(),
      );
    });
  }
}
