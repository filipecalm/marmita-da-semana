import 'package:flutter/material.dart';

/// Tema do Marmita da Semana: o mesmo verde do DietOS usado no
/// Proteína do Dia, sobre fundo claro, com laranja para o que já foi
/// feito. Cores simples, texto grande, botões grandes: o uso é na
/// cozinha e no mercado, com pressa e com a mão ocupada.
class AppColors {
  static const Color green = Color(0xFF2E7D32);
  static const Color greenLight = Color(0xFFE8F5E9);
  static const Color orange = Color(0xFFEF6C00);
  static const Color background = Color(0xFFF7F7F2);
  static const Color ink = Color(0xFF212121);
  static const Color muted = Color(0xFF757575);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          primary: AppColors.green,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
        ),
      );
}
