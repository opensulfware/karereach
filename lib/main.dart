import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:karereach/app/core/theme.dart';
import 'package:karereach/app/core/router.dart';

void main() {
  runApp(const ProviderScope(child: KareReachApp()));
}

class KareReachApp extends ConsumerWidget {
  const KareReachApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'KareReach AI',
      theme: AppTheme.lightTheme,
      routerConfig: router,

      // Localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('fr'), // French
      ],

      debugShowCheckedModeBanner: false,
    );
  }
}
