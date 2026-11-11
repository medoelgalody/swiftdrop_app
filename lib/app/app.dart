import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization/app_localizations.dart';
import '../features/auth/presentation/auth_state.dart';
import '../features/profile/presentation/profile_providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class SwiftDropApp extends ConsumerWidget {
  const SwiftDropApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(sessionBootstrapProvider); // restore session on launch
    final settings = ref.watch(settingsProvider);
    AppLocalizations.setLanguageCode(settings.language.code);

    return MaterialApp.router(
      title: 'SwiftDrop',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      locale: Locale(settings.language.code),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
