import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pinartrip_ui/pinartrip_ui.dart';

import 'features/home/home_page.dart';

void main() => runApp(const ProviderScope(child: TripApp()));

final router = GoRouter(
  routes: [GoRoute(path: '/', builder: (_, state) => const HomePage())],
);

class TripApp extends StatelessWidget {
  const TripApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'PinarTrip Conductor',
    debugShowCheckedModeBanner: false,
    theme: tripTheme(Brightness.light),
    darkTheme: tripTheme(Brightness.dark),
    routerConfig: router,
  );
}
