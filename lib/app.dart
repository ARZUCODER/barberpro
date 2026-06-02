// lib/app.dart

import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/theme_provider.dart';
import 'package:barberpro/core/services/money_service.dart';
import 'package:barberpro/core/widgets/web_mockup_wrapper.dart';
import 'package:barberpro/features/authentication/presentation/screens/splash_screen.dart';
import 'package:barberpro/main.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeState = ref.watch(themeProvider);
    // Rebuild the whole app when the user switches display currency.
    ref.watch(currencyControllerProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'Barber Pro',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: AppTheme.getTheme(
          isDark: false, primaryColor: themeState.primaryColor),
      darkTheme: AppTheme.getTheme(
          isDark: true, primaryColor: themeState.primaryColor),
      themeMode: themeState.themeMode,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: WebMockupWrapper(child: child!),
        );
      },
      home: const SplashScreen(),
    );
  }
}