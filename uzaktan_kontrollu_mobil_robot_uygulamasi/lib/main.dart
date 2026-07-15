import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/di/locator.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/locale_provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_theme.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/theme_provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/l10n/app_localizations.dart';
import 'core/router/app_router.dart';
import 'core/router/app_router_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  AppLocator.setup();
  // Onceki oturumdan kalan token'lari (varsa) bellege yukle.
  await AppLocator.authSession.load();

  final themeProvider = ThemeProvider();
  await themeProvider.load();
  final localeProvider = LocaleProvider();
  await localeProvider.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: localeProvider),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  final GoRouter? router;

  const MyApp({super.key, this.router});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final GoRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter =
        widget.router ??
        AppRouter.createRouter(initialLocation: AppRouterConstants.loginPath);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _appRouter,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: theme.themeMode,
      locale: localeProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
