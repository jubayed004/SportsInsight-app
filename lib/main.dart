import 'dart:io';

import 'package:betwise_app/helper/local_db/local_db.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart'; // 👈 RevenueCat SDK

import 'core/dependency/get_it_injection.dart';
import 'core/dependency/getx_injection.dart';
import 'core/route/routes.dart';
import 'helper/device_utils/device_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DeviceUtils.lockDevicePortrait();

  initDependencies();

  // 👇 RevenueCat setup
  final testApiKey = Platform.isAndroid? "goog_DbOWCMALsgmNYGlEHmLZgzXaSHs" : "appl_nYLLCBSTjmTqLdIRyRyBklOCcVB"; // replace with your test key
  const liveApiKey = "appl_live_xxxxxxxxxxxxx";

  final apiKey = kReleaseMode ? liveApiKey : testApiKey;
  DBHelper dbHelper = DBHelper();
  await Purchases.configure(
    PurchasesConfiguration(apiKey)..appUserID = await dbHelper.getUserId()
  );

  // 👇 Optional: listen to subscription updates
  Purchases.addCustomerInfoUpdateListener((customerInfo) {
    debugPrint("🔔 RevenueCat Customer Info Updated: $customerInfo");
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(393, 852),
      builder: (context, child) {
        return GetMaterialApp.router(
          debugShowCheckedModeBanner: false,
          routeInformationParser: AppRouter.route.routeInformationParser,
          routerDelegate: AppRouter.route.routerDelegate,
          routeInformationProvider: AppRouter.route.routeInformationProvider,
        );
      },
    );
  }
}
