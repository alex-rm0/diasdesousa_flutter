import 'package:material_ui/material_ui.dart';

class Cores {
  Cores._();
  static const laranja = Color(0xFFEF6A0D);
  static const laranjaClaro = Color(0xFFFFF1E6);
  static const texto = Color(0xFF1A1A1A);
  static const textoSecundario = Color(0xFF6B6B6B);
  static const fundo = Color(0xFFF4F5F7);
  static const linha = Color(0xFFE6E7EA);
  static const verde = Color(0xFF1E8E5A);
  static const verdeClaro = Color(0xFFE5F5EC);
  static const azul = Color(0xFF2F6FDE);
  static const azulClaro = Color(0xFFE8F0FD);
}

ThemeData criarTema() {
  final esquema = ColorScheme.fromSeed(
    seedColor: Cores.laranja,
    primary: Cores.laranja,
    onPrimary: Colors.white,
    surface: Colors.white,
    onSurface: Cores.texto,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    dividerColor: Cores.linha,
    textTheme: Typography.blackMountainView.apply(bodyColor: Cores.texto, displayColor: Cores.texto),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: Cores.linha),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Cores.fundo,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Cores.laranja, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Cores.texto,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        side: const BorderSide(color: Cores.linha),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}
