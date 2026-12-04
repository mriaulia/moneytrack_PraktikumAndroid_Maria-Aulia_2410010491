import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget aplikasi MoneyTrack.
///
/// Menggunakan ConsumerWidget (dari flutter_riverpod) agar seluruh
/// widget di bawahnya bisa mengakses Provider / Notifier.
class MoneyTrackApp extends ConsumerWidget {
  const MoneyTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'MoneyTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}