import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Tema global de GameVault.
/// Paleta: índigo noche + magenta (acciones) + turquesa (estado) + ámbar (estrellas).
class Tema {
  static const Color noche = Color(0xFF15122E);
  static const Color panel = Color(0xFF201C42);
  static const Color linea = Color(0xFF2F2A5C);
  static const Color magenta = Color(0xFFFF4FD8);
  static const Color turquesa = Color(0xFF3DE0C8);
  static const Color ambar = Color(0xFFFFC94D);
  static const Color rojo = Color(0xFFFF5C7A);
  static const Color texto = Color(0xFFF4F1FF);
  static const Color suave = Color(0xFFA49FC8);

  /// Tipografía de títulos (Unbounded)
  static TextStyle display(
    double size, {
    Color color = texto,
    FontWeight peso = FontWeight.w700,
    double? altura,
  }) =>
      GoogleFonts.unbounded(
        fontSize: size,
        fontWeight: peso,
        color: color,
        height: altura,
        letterSpacing: -0.3,
      );

  static ThemeData oscuro() {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.dark);
    return base.copyWith(
      scaffoldBackgroundColor: noche,
      colorScheme: ColorScheme.fromSeed(
        seedColor: magenta,
        brightness: Brightness.dark,
        primary: magenta,
        secondary: turquesa,
        surface: panel,
      ),
      textTheme: GoogleFonts.dmSansTextTheme(base.textTheme).apply(
        bodyColor: texto,
        displayColor: texto,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: noche,
        foregroundColor: texto,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: display(17),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: panel,
        labelStyle: const TextStyle(color: suave),
        hintStyle: const TextStyle(color: suave),
        prefixIconColor: suave,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: linea),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: linea),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: magenta, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: rojo),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: panel,
        contentTextStyle: GoogleFonts.dmSans(color: texto, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: linea),
        ),
      ),
    );
  }

  /// Color de cada plataforma (etiqueta del cartucho)
  static Color colorPlataforma(String plataforma) {
    switch (plataforma) {
      case 'PlayStation':
        return const Color(0xFF4D8BFF);
      case 'Xbox':
        return const Color(0xFF3DDC84);
      case 'Nintendo':
        return const Color(0xFFFF5C5C);
      case 'Móvil':
        return const Color(0xFFFFB347);
      case 'Todas':
        return magenta;
      default: // PC
        return const Color(0xFF8C7CFF);
    }
  }

  /// Degradado del arte de la portada
  static List<Color> coloresPlataforma(String plataforma) {
    final c = colorPlataforma(plataforma);
    return [c, Color.lerp(c, noche, 0.72)!];
  }

  static IconData iconoPlataforma(String plataforma) {
    switch (plataforma) {
      case 'PlayStation':
        return Icons.sports_esports_rounded;
      case 'Xbox':
        return Icons.videogame_asset_rounded;
      case 'Nintendo':
        return Icons.gamepad_rounded;
      case 'Móvil':
        return Icons.smartphone_rounded;
      case 'Todas':
        return Icons.apps_rounded;
      default:
        return Icons.computer_rounded;
    }
  }

  /// Color del método HTTP (para la pantalla Servidor)
  static Color colorMetodo(String metodo) {
    switch (metodo) {
      case 'GET':
        return turquesa;
      case 'POST':
        return const Color(0xFF6FA8FF);
      case 'PUT':
        return ambar;
      case 'DELETE':
        return rojo;
      default:
        return suave;
    }
  }
}
