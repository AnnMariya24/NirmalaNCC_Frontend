import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'router/app_router.dart';
import 'providers/theme_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const NCCApp(),
    ),
  );
}

class NCCApp extends StatelessWidget {
  const NCCApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. We removed the "final themeProvider = ..." line here
    // 2. The Consumer handles the listening for us
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: "Nirmala NCC",
          routerConfig: appRouter,

          // Using the themeProvider from the builder
          themeMode: themeProvider.themeMode,

          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: Colors.grey[100],
            cardColor: Colors.white,
            // Ensure text color adapts automatically
            textTheme: const TextTheme(
              bodyLarge: TextStyle(color: Colors.black87),
            ),
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0B1220),
            cardColor: const Color(0xFF1F2937),
            textTheme: const TextTheme(
              bodyLarge: TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }
}
