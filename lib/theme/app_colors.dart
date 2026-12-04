import 'package:flutter/material.dart';

// =============================================================
// PALETA DE COLORES
//
// Estilo clínico moderno: azul índigo como color principal,
// neutros fríos (slate) y verde / rosa para ingresos y salidas.
// Los nombres anteriores se conservan para no romper pantallas.
// =============================================================

class AppColors {
  // =====================================================
  // PRINCIPAL
  // =====================================================

  static const Color primary = Color(0xFF3B5BDB);
  static const Color primaryDark = Color(0xFF2B44B0);
  static const Color primaryLight = Color(0xFF6C8AF0);

  /// Fondo suave para chips, avisos y elementos seleccionados.
  static const Color primarySoft = Color(0xFFEDF1FF);
  static const Color primarySoftBorder = Color(0xFFD3DCFF);

  /// Degradado para cabeceras y logotipo.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4C6EF5), Color(0xFF3B5BDB), Color(0xFF364FC7)],
  );

  // =====================================================
  // SUPERFICIES
  // =====================================================

  static const Color background = Color(0xFFF5F7FB);
  static const Color surface = Colors.white;
  static const Color surfaceMuted = Color(0xFFF1F4F9);
  static const Color white = Colors.white;

  // =====================================================
  // INVENTARIO
  // =====================================================

  static const Color ingreso = Color(0xFF12B886);
  static const Color ingresoSoft = Color(0xFFE6FCF5);

  static const Color salida = Color(0xFFF03E5E);
  static const Color salidaSoft = Color(0xFFFFF0F3);

  static const Color buscar = Color(0xFFF59F00);

  // =====================================================
  // TEXTOS
  // =====================================================

  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // =====================================================
  // BORDES Y CAMPOS
  // =====================================================

  static const Color border = Color(0xFFE5E9F0);
  static const Color divider = Color(0xFFEEF1F6);

  static const Color inputBackground = Color(0xFFF4F6FA);
  static const Color inputBorder = Color(0xFFDDE3EC);

  // =====================================================
  // ESTADOS
  // =====================================================

  static const Color success = Color(0xFF0CA678);
  static const Color successSoft = Color(0xFFE6FCF5);

  static const Color error = Color(0xFFE03131);
  static const Color errorSoft = Color(0xFFFFF5F5);

  static const Color warning = Color(0xFFF08C00);
  static const Color warningSoft = Color(0xFFFFF9DB);

  // =====================================================
  // SOMBRAS
  // =====================================================

  /// Sombra muy suave para tarjetas.
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x0A0F172A),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x050F172A),
      blurRadius: 2,
      offset: Offset(0, 1),
    ),
  ];
}
