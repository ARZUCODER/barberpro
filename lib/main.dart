// lib/main.dart

import 'package:barberpro/app.dart';
import 'package:barberpro/core/providers/theme_provider.dart';
import 'package:barberpro/core/services/currency_service.dart';
import 'package:barberpro/core/services/notification_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (!kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
      appleProvider: kDebugMode ? AppleProvider.debug : AppleProvider.appAttest,
    );
  }

  final prefs = await SharedPreferences.getInstance();

  timeago.setLocaleMessages('uz', _UzMessages());
  timeago.setLocaleMessages('ru', timeago.RuMessages());
  timeago.setLocaleMessages('en', timeago.EnMessages());

  runApp(
    ProviderScope(
      overrides: [
        themeProvider.overrideWith((ref) => ThemeNotifier(prefs)),
      ],
      child: EasyLocalization(
        supportedLocales: const [Locale('uz'), Locale('ru'), Locale('en')],
        path: 'assets/translations',
        fallbackLocale: const Locale('uz'),
        child: const AppInitializer(),
      ),
    ),
  );
}

class _UzMessages implements timeago.LookupMessages {
  @override String prefixAgo() => '';
  @override String prefixFromNow() => '';
  @override String suffixAgo() => 'oldin';
  @override String suffixFromNow() => 'keyin';
  @override String lessThanOneMinute(int seconds) => 'bir necha soniya';
  @override String aboutAMinute(int minutes) => 'taxminan 1 daqiqa';
  @override String minutes(int minutes) => '$minutes daqiqa';
  @override String aboutAnHour(int minutes) => 'taxminan 1 soat';
  @override String hours(int hours) => '$hours soat';
  @override String aDay(int hours) => '1 kun';
  @override String days(int days) => '$days kun';
  @override String aboutAMonth(int days) => 'taxminan 1 oy';
  @override String months(int months) => '$months oy';
  @override String aboutAYear(int year) => 'taxminan 1 yil';
  @override String years(int years) => '$years yil';
  @override String wordSeparator() => ' ';
}

class AppInitializer extends ConsumerStatefulWidget {
  const AppInitializer({super.key});

  @override
  ConsumerState<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends ConsumerState<AppInitializer> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!kIsWeb) {
        ref.read(notificationServiceProvider).initNotifications(ref);
      }
      // Load latest exchange rates so USD/RUB prices are accurate.
      ref.read(currencyServiceProvider).refreshRates();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Ilova ochiq vaqtda kelgan push-xabarlarni SnackBar'da ko'rsatish
    ref.listen<RemoteMessage?>(newNotificationProvider, (_, message) {
      if (message != null && message.notification != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message.notification!.title ?? '', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(message.notification!.body ?? ''),
              ],
            ),
          ),
        );
      }
    });

    return const MyApp();
  }
}