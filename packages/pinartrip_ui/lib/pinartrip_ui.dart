import 'package:flutter/material.dart';

ThemeData tripTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: dark
        ? const Color(0xff101e1a)
        : const Color(0xfff7f9f8),
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xff087f5b),
      brightness: brightness,
      primary: dark ? const Color(0xff72e4ba) : const Color(0xff087f5b),
      secondary: dark ? const Color(0xffa9caff) : const Color(0xff2563eb),
      onSurface: dark ? Colors.white : const Color(0xff162b26),
    ),
  );
}

class Welcome extends StatelessWidget {
  const Welcome({
    super.key,
    required this.role,
    required this.icon,
    required this.status,
    required this.retry,
    this.body,
  });
  final String role;
  final IconData icon;
  final String status;
  final VoidCallback? retry;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: theme.colorScheme.primary, size: 64),
                Text(
                  'PinarTrip',
                  style: theme.textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  role,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.secondary,
                  ),
                ),
                if (body != null)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: body,
                  ),
                const SizedBox(height: 24),
                const Text('Pinar del Río · Prototipo local'),
                const SizedBox(height: 12),
                Semantics(
                  liveRegion: true,
                  child: Text(status, textAlign: TextAlign.center),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: retry,
                  child: const Text('Comprobar conexión'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
