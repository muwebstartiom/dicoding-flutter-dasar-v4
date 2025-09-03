import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:s2/data/api/api_services.dart';
import 'package:s2/data/local/local_database_service.dart';
import 'package:s2/data/local/shared_preferences_service.dart';
import 'package:s2/data/local/notification_service.dart';
import 'package:s2/provider/bookmark/local_database_provider.dart';
import 'package:s2/provider/detail/resto_detail_provider.dart';
import 'package:s2/provider/home/resto_list_provider.dart' as list_provider;
import 'package:s2/provider/home/resto_search_provider.dart' as search_provider;
import 'package:s2/provider/main/index_nav_provider.dart';
import 'package:s2/provider/theme/theme_provider.dart';
import 'package:s2/provider/notif/notif_provider.dart';

import 'package:s2/screen/detail/detail_screen.dart';
import 'package:s2/screen/home/splash_screen.dart';
import 'package:s2/screen/main/main_screen.dart';
import 'package:s2/static/navigation_route.dart';
import 'package:s2/style/theme/resto_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final spService = SharedPreferencesService(prefs);
  // Notifications
  final notificationService = NotificationService();
  await notificationService.init();
  await notificationService.configureLocalTimeZone();

  final isReminderOn = spService.getReminderSetting();
  if (isReminderOn) {
    await notificationService.cancelNotification();
    await notificationService.scheduleDailyElevenAMNotification();
  }

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => ApiServices()),

        Provider.value(value: spService),

        ChangeNotifierProvider(
          create: (ctx) => ThemeProvider(ctx.read<SharedPreferencesService>()),
        ),

        // Notifications
        Provider.value(value: notificationService),
        ChangeNotifierProvider(
          create: (_) => NotifProvider(notificationService),
        ),

        ChangeNotifierProvider(create: (_) => IndexNavProvider()),
        ChangeNotifierProvider(
          create: (ctx) =>
              list_provider.RestoListProvider(ctx.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => RestoDetailProvider(ctx.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) =>
              search_provider.RestoSearchProvider(ctx.read<ApiServices>()),
        ),
        Provider(create: (_) => LocalDatabaseService()),
        ChangeNotifierProvider(
          create: (ctx) =>
              LocalDatabaseProvider(ctx.read<LocalDatabaseService>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        final light = RestoTheme.lightTheme.copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme),
        );
        final dark = RestoTheme.darkTheme.copyWith(
          textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
        );

        return MaterialApp(
          title: 'Restaurant App',
          theme: light,
          darkTheme: dark,
          themeMode: themeProvider.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          initialRoute: NavigationRoute.splashRoute.name,
          routes: {
            NavigationRoute.splashRoute.name: (_) => const SplashScreen(),
            NavigationRoute.mainRoute.name: (_) => const MainScreen(),
            NavigationRoute.detailRoute.name: (context) => DetailScreen(
              restoId: ModalRoute.of(context)!.settings.arguments as String,
            ),
          },
        );
      },
    );
  }
}
