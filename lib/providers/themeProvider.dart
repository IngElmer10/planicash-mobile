import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../main.dart';

class ThemeProvider extends SafeChangeNotifier {
  bool _isDarkMode = false;
  static const String _themeKey = 'is_dark_mode';

  bool get isDarkMode => _isDarkMode;

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_themeKey) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, _isDarkMode);
    notifyListeners();
  }

  ThemeData get lightTheme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0), // Azul marino
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        cardColor: Colors.white,
        // Bottom Navigation Bar en modo claro
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: Color(0xFF1565C0), // Azul marino
          unselectedItemColor: Colors.grey,
        ),
        // Iconos en modo claro
        iconTheme: const IconThemeData(
          color: Color(0xFF1565C0), // Azul marino
        ),
      );

  ThemeData get darkTheme => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
          // Paleta oscura personalizada
          background: const Color(0xFF121212), // Fondo principal oscuro
          surface: const Color(0xFF2A2A2A), // Superficies (cards, containers) - plomo oscuro
          primary: Colors.white, // Primario BLANCO para modo oscuro
          onBackground: Colors.white, // Texto sobre fondo
          onSurface: Colors.white, // Texto sobre superficies
          secondary: const Color(0xFF424242), // Secundario gris oscuro
        ),
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212), // Negro muy oscuro
        cardColor: const Color(0xFF2A2A2A), // Tarjetas en plomo oscuro
        canvasColor: const Color(0xFF1E1E1E), // Canvas gris muy oscuro
        
        // Bottom Navigation Bar en modo oscuro
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: const Color(0xFF1E1E1E), // Fondo oscuro
          selectedItemColor: Colors.white, // BLANCO cuando está seleccionado
          unselectedItemColor: const Color(0xFF808080), // Gris para no seleccionados
          elevation: 0,
        ),
        
        // AppBar en modo oscuro
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1E1E1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        
        // Iconos en modo oscuro
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
        
        // TextTheme en modo oscuro
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white),
          bodyMedium: TextStyle(color: Colors.white),
          titleLarge: TextStyle(color: Colors.white),
        ),
        
        // Botones elevados en modo oscuro
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF3A3A3A), // Plomo con gradiente
            foregroundColor: Colors.white, // Texto blanco
            elevation: 4,
          ),
        ),
        
        // Input decoration en modo oscuro
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF2A2A2A),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF424242)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF424242)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white, width: 2),
          ),
          labelStyle: const TextStyle(color: Color(0xFFB0B0B0)),
          hintStyle: const TextStyle(color: Color(0xFF808080)),
        ),
      );
}


