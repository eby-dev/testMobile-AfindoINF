import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/app_routes.dart';
import 'app/app_theme.dart';

class ELearningApp extends StatelessWidget {
  const ELearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'E-Learning',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialBinding: AppRoutes.initialBindings,
      initialRoute: AppRoutes.home,
      getPages: AppRoutes.pages,
    );
  }
}
