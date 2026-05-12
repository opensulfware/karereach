import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:karereach/app/core/theme.dart';
import 'package:karereach/app/core/router.dart';
import 'package:karereach/app/providers/locale_provider.dart';
import 'package:karereach/app/providers/connectivity_provider.dart';
import 'package:karereach/app/providers/consultation_provider.dart';

void main() {
  runApp(const ProviderScope(child: KareReachApp()));
}

class KareReachApp extends ConsumerStatefulWidget {
  const KareReachApp({super.key});

  @override
  ConsumerState<KareReachApp> createState() => _KareReachAppState();
}

class _KareReachAppState extends ConsumerState<KareReachApp> {
  ConnectivityStatus? _previousStatus;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    // Listen for connectivity changes and auto-sync when coming back online
    ref.listen<AsyncValue<ConnectivityStatus>>(connectivityProvider, (
      previous,
      next,
    ) {
      next.whenData((status) {
        final wasOffline = _previousStatus == ConnectivityStatus.offline;
        final isNowOnline = status == ConnectivityStatus.online;

        if (wasOffline && isNowOnline) {
          ref.read(consultationsProvider.notifier).syncOfflineConsultations();
        }

        _previousStatus = status;
      });
    });

    return MaterialApp.router(
      title: 'KareReach AI',
      theme: AppTheme.lightTheme,
      routerConfig: router,

      // Localization
      locale: locale,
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
