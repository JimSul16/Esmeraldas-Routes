import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Paleta de Esmeraldas Explorer (seccion 7.1 del documento de contexto).
class ColoresApp {
  static const turquesa = Color(0xFF0E9AA7);
  static const manglar = Color(0xFF2E7D5B);
  static const arena = Color(0xFFFAF5EC);
  static const coral = Color(0xFFFF7A59);
  static const noche = Color(0xFF0F1A1C);
}

class TemaApp {
  static const radio = 18.0;

  static ThemeData claro() => _construir(Brightness.light);
  static ThemeData oscuro() => _construir(Brightness.dark);

  static ThemeData _construir(Brightness brillo) {
    final esClaro = brillo == Brightness.light;
    final esquema = ColorScheme.fromSeed(
      seedColor: ColoresApp.turquesa,
      brightness: brillo,
      secondary: ColoresApp.manglar,
      tertiary: ColoresApp.coral,
      surface: esClaro ? ColoresApp.arena : ColoresApp.noche,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      brightness: brillo,
      scaffoldBackgroundColor: esquema.surface,
    );

    final textoBase = GoogleFonts.interTextTheme(base.textTheme);
    final titulos = GoogleFonts.outfitTextTheme(base.textTheme);
    final texto = textoBase.copyWith(
      displayLarge: titulos.displayLarge,
      displayMedium: titulos.displayMedium,
      displaySmall: titulos.displaySmall,
      headlineLarge: titulos.headlineLarge,
      headlineMedium: titulos.headlineMedium,
      headlineSmall: titulos.headlineSmall,
      titleLarge: titulos.titleLarge?.copyWith(fontWeight: FontWeight.w600),
      titleMedium: titulos.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );

    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radio),
    );

    return base.copyWith(
      textTheme: texto.apply(
        bodyColor: esquema.onSurface,
        displayColor: esquema.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: esquema.surface,
        foregroundColor: esquema.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        // ThemeData.textTheme aun no trae tamanos (se agregan en Theme.of),
        // por eso el tamano del titulo se fija aqui.
        titleTextStyle: texto.titleLarge?.copyWith(
          color: esquema.onSurface,
          fontSize: 22,
        ),
      ),
      cardTheme: CardThemeData(
        shape: forma,
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        color: esClaro ? Colors.white : esquema.surfaceContainerHigh,
        margin: EdgeInsets.zero,
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: forma,
          minimumSize: const Size(48, 52),
          textStyle: texto.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: forma,
          minimumSize: const Size(48, 52),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: esClaro ? Colors.white : esquema.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radio),
          borderSide: BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: esClaro ? Colors.white : esquema.surfaceContainer,
        indicatorColor: esquema.primaryContainer,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
