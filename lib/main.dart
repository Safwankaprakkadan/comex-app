import 'package:comex/screens/view/contact_form.dart';
import 'package:comex/screens/view/home_screen.dart';
import 'package:comex/screens/view/splash_screen.dart';
import 'package:comex/test/data_screen.dart';
import 'package:comex/test/qr_scanning.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'COMEX',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // initialRoute: '/qr-scan',
      initialRoute: '/splash',
      routes: {
        '/qr-scan': (context) => const QRScannerPage(),


        '/splash': (context) => const SplashScreen(),
        '/home': (context) => HomeScreen(),
        '/contact-form': (context) => ContactFormScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

