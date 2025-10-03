import 'package:chat_app/constants/routes/app_pages.dart';
import 'package:chat_app/constants/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/foundation.dart'; // for kIsWeb

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chat App',
      initialRoute: kIsWeb ? AppRoutes.loginWeb : AppRoutes.onBoardingScreen,
      getPages: AppPages.pages,
    );
  }
}
