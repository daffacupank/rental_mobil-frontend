import 'package:flutter/material.dart';
import 'screens/register_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  // Mendefinisikan warna kustom
  static const Color aquaColor = Color.fromRGBO(0, 255, 255, 1.0);
  static const Color darkBlueColor = Color.fromRGBO(0, 0, 139, 1.0);

  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rental Mobil',
      theme: ThemeData(
        primarySwatch: MaterialColor(darkBlueColor.value, {
          50: darkBlueColor.withOpacity(0.1),
          100: darkBlueColor.withOpacity(0.2),
          200: darkBlueColor.withOpacity(0.3),
          300: darkBlueColor.withOpacity(0.4),
          400: darkBlueColor.withOpacity(0.5),
          500: darkBlueColor.withOpacity(0.6),
          600: darkBlueColor.withOpacity(0.7),
          700: darkBlueColor.withOpacity(0.8),
          800: darkBlueColor.withOpacity(0.9),
          900: darkBlueColor,
        }),
        colorScheme: ColorScheme.light(
          primary: darkBlueColor, // Warna utama menggunakan Dark Blue
          secondary: aquaColor, // Warna aksen menggunakan Aqua
          surface: Colors.white,
          error: Colors.red,
          onPrimary: Colors.white, // Warna teks pada primary
          onSecondary: darkBlueColor, // Warna teks pada secondary
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: const Color.fromARGB(255, 9, 9, 9)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: darkBlueColor.withOpacity(0.5)),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: darkBlueColor,
            foregroundColor: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(foregroundColor: const Color.fromARGB(255, 12, 12, 12)),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: darkBlueColor,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: RegisterScreen(),
    );
  }
}
