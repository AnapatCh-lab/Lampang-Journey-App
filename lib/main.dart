import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:fast_cached_network_image/fast_cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    as localizations;
import 'package:thaijourney/l10n/app_localizations.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
import 'package:thaijourney/constant/themeprovider.dart';
import 'constant/constant.dart';
import 'core/firebase_options.dart';
import 'page/account/account.dart';
import 'page/home/home.dart';
import 'page/map/map.dart';
import 'util/splash_screen.dart';
import 'page/suggest/suggest.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error) {
    // Keep the Flutter UI available when Firebase configuration is missing.
    debugPrint('Firebase initialization failed: $error');
  }

  try {
    await FastCachedImageConfig.init(
      clearCacheAfter: const Duration(days: 90),
    );
  } catch (error) {
    debugPrint('Image cache initialization failed: $error');
  }

  await SystemChrome.setPreferredOrientations(const [
    DeviceOrientation.portraitUp,
  ]);

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: themeProvider.getTheme,
      locale: themeProvider.locale,
      supportedLocales: [
        Locale('en'),
        Locale('th'),
      ],
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        localizations.GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: AnimatedSplashScreen(
        splash: Image.asset('assets/logo/bus-journey.gif'),
        animationDuration: Duration(milliseconds: 3000),
        nextScreen: const Splash(),
        splashIconSize: SizeConfig.height(30),
        splashTransition: SplashTransition.fadeTransition,
        pageTransitionType: PageTransitionType.bottomToTop,
      ),
      routes: {
        '/home': (context) => const MyHome(),
        '/suggest': (context) => const SuggestPage(),
        '/map': (context) => MapPage(),
        '/account': (context) => const AccountPage(),
      },
    );
  }
}
