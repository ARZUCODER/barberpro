import 'package:barberpro/features/landing/presentation/screens/landing_home_screen.dart';
import 'package:barberpro/features/landing/presentation/screens/web_delete_account_screen.dart';
import 'package:barberpro/features/landing/presentation/screens/web_demo_screen.dart';
import 'package:barberpro/features/landing/presentation/screens/web_privacy_screen.dart';
import 'package:barberpro/features/landing/presentation/screens/web_terms_screen.dart';
import 'package:barberpro/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  usePathUrlStrategy();

  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const LandingApp());
}

class LandingApp extends StatelessWidget {
  const LandingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BarberPro - Book Your Barber',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFD4AF37),
        scaffoldBackgroundColor: Colors.black,
        fontFamily: GoogleFonts.manrope().fontFamily,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFD4AF37),
          background: Colors.black,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const LandingHomeScreen(),
        '/privacy': (context) => const WebPrivacyScreen(),
        '/terms': (context) => const WebTermsScreen(),
        '/delete-account': (context) => const WebDeleteAccountScreen(),
        '/demo': (context) => const WebDemoScreen(),
      },
    );
  }
}