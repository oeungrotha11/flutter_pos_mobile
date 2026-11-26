import 'package:flutter/material.dart';
import 'package:pos_mobile/provider/app_provider.dart';
import 'package:pos_mobile/routes/app_route.dart';
import 'package:pos_mobile/screens/login_screen.dart';
import 'package:pos_mobile/screens/register_screen.dart';
import 'package:device_preview/device_preview.dart';
import 'package:pos_mobile/screens/home_screen.dart';
import 'package:pos_mobile/models/product.dart';
import 'package:pos_mobile/screens/product_detail_screen.dart';
import 'package:pos_mobile/screens/splash_screen.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    DevicePreview(
      builder: (context) {
        return MultiProvider(providers: providers, child: MyApp());
      },
    ),

    // MultiProvider(providers: providers, child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS System',
      // home: SplashScreen(),
      initialRoute: AppRoute.root,
      routes: {
        AppRoute.root: (context) => const SplashScreen(),
        AppRoute.home: (context) => const HomeScreen(),
        AppRoute.login: (context) => const LoginScreen(),
        AppRoute.register: (context) => const RegisterScreen(),
        AppRoute.shop: (context) => const HomeScreen(initialIndex: 0),
        AppRoute.explore: (context) => const HomeScreen(initialIndex: 1),
        AppRoute.cart: (context) => const HomeScreen(initialIndex: 2),
        AppRoute.favorite: (context) => const HomeScreen(initialIndex: 3),
        AppRoute.account: (context) => const HomeScreen(initialIndex: 4),
      },
      onGenerateRoute: (settings) {
        if (settings.name == AppRoute.productDetail) {
          final product = settings.arguments;
          if (product is! Product) {
            throw ArgumentError(
              'A Product argument is required for ${AppRoute.productDetail}.',
            );
          }

          return MaterialPageRoute(
            settings: settings,
            builder: (context) => ProductDetailScreen(product: product),
          );
        }

        return null;
      },
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: Colors.blue,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Color(0xFFF2F2F2),
      ),
    );
  }
}
