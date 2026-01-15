import 'package:amenities_deliverer/app_themes.dart';
import 'package:amenities_deliverer/l10n/app_localizations.dart';
import 'package:amenities_deliverer/providers/locale_provider.dart';
import 'package:amenities_deliverer/providers/theme_provider.dart';
import 'package:amenities_deliverer/screens/deliverer_home_screen.dart';
import 'package:amenities_deliverer/screens/deliverer_login_screen.dart';
import 'package:amenities_deliverer/screens/deliverer_order_details_screen.dart';
import 'package:amenities_deliverer/screens/deliverer_profile_screen.dart';
import 'package:amenities_deliverer/screens/splash_screen.dart';
import 'package:amenities_deliverer/services/preferences_service.dart';
import 'package:amenities_deliverer/utilities/navigation_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';


void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  @override
  Widget build(BuildContext context) {
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeProvider);
    final preferencesService = ref.watch(preferencesServiceProvider);

    return FutureBuilder<double>(
      future: preferencesService.getFontSize(),
      builder: (context, snapshot) {
        final fontSize = snapshot.data ?? 16.0;
        return MaterialApp(
          title: 'Amenities Deliverer App',
          theme: AppThemes.lightTheme.copyWith(
            textTheme: AppThemes.lightTheme.textTheme.apply(
              fontSizeFactor: fontSize / 16.0,
            ),
          ),
          darkTheme: AppThemes.darkTheme.copyWith(
            textTheme: AppThemes.darkTheme.textTheme.apply(
              fontSizeFactor: fontSize / 16.0,
            ),
          ),
          themeMode: themeMode,
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en'),
            Locale('sw'),
          ],
          navigatorKey: NavigationService.navigatorKey,
          initialRoute: NavigationService.splash,
          routes: {
            NavigationService.splash: (context) => const SplashScreen(),
            NavigationService.delivererLogin: (context) => const DelivererLoginScreen(),
            NavigationService.delivererHome: (context) => const DelivererHomeScreen(),
            NavigationService.delivererOrderDetails: (context) => DelivererOrderDetailsScreen(
                  orderId: (ModalRoute.of(context)!.settings.arguments as Map)['orderId'],
                ),
            NavigationService.delivererProfile: (context) => const DelivererProfileScreen(),
          },
        );
      },
    );
  }
}