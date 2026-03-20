import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:room_flex/l10n/app_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/routes/app_routes.dart';
import 'package:sizer/sizer.dart';

import 'package:room_flex/features/properties/data/models/properties_models.dart';
import 'package:room_flex/features/properties/data/models/room_asset_model.dart';
import 'package:room_flex/features/dashboard/data/models/announcement_model.dart';

import 'package:room_flex/configs/resources/resources.dart';
import 'configs/utils/shared_prefs.dart';
import 'configs/theme/theme_provider.dart';
import 'configs/utils/settings_provider.dart';
import 'configs/networking/api_config_service.dart';
import 'injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize shared preferences or any async setup
  await SharedPrefs.init();
  await Hive.initFlutter();

  // Register Hive Adapters
  Hive.registerAdapter(PropertyAdapter());
  Hive.registerAdapter(PropertyFloorAdapter());
  Hive.registerAdapter(PropertyRoomAdapter());
  Hive.registerAdapter(PropertyBedAdapter());
  Hive.registerAdapter(RoomAssetAdapter());
  Hive.registerAdapter(AnnouncementAdapter());

  await Hive.openBox<Property>('properties');
  await Hive.openBox<Announcement>('announcements');

  // Initialize API Configuration from assets
  await ApiConfigService.initialize();

  runApp(Injector(myApp: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, SettingsProvider>(
      builder: (context, themeProvider, settingsProvider, _) {
        // Update system UI based on theme
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: themeProvider.isDarkMode
                ? Colors.black
                : context.colors.scaffoldBackground,
            statusBarIconBrightness: themeProvider.isDarkMode
                ? Brightness.light
                : Brightness.dark,
            statusBarBrightness: themeProvider.isDarkMode
                ? Brightness.dark
                : Brightness.light,
          ),
        );

        return Sizer(
          builder: (context, orientation, deviceType) {
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
              child: MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.noScaling),
                child: MaterialApp.router(
                  title: "Room Flex",
                  locale: settingsProvider.locale,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  supportedLocales: AppLocalizations.supportedLocales,
                  theme: themeProvider.themeData,
                  darkTheme: ThemeProvider.darkTheme,
                  themeMode: themeProvider.isDarkMode
                      ? ThemeMode.dark
                      : ThemeMode.light,
                  debugShowCheckedModeBanner: false,
                  routerConfig: AppRoutes.router,
                  builder: (context, child) {
                    return Directionality(
                      textDirection: TextDirection.ltr,
                      child: child!,
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
