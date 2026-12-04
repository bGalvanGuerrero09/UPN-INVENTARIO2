import 'package:flutter/material.dart';

import 'app_colors.dart';

// =============================================================
// ESTILOS DE TEXTO
// Jerarquía clara: títulos compactos con letra ajustada,
// textos secundarios en gris frío.
// =============================================================

class AppTextStyles {
  // =====================================================
  // APP BAR (la barra ahora es clara, el texto oscuro)
  // =====================================================

  static const TextStyle appBarTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  // =====================================================
  // TÍTULOS PRINCIPALES
  // =====================================================

  static const TextStyle title = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.6,
    height: 1.2,
    color: AppColors.textPrimary,
  );

  // =====================================================
  // SUBTÍTULOS
  // =====================================================

  static const TextStyle subtitle = TextStyle(
    fontSize: 15,
    height: 1.4,
    color: AppColors.textSecondary,
  );

  // =====================================================
  // TÍTULOS DE SECCIÓN
  // =====================================================

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
    color: AppColors.textPrimary,
  );

  // =====================================================
  // LABELS
  // =====================================================

  static const TextStyle label = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // =====================================================
  // BOTONES
  // =====================================================

  static const TextStyle button = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
    color: Colors.white,
  );

  // =====================================================
  // BOTONES DEL HOME
  // =====================================================

  static const TextStyle menuButton = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: Colors.white,
  );

  // =====================================================
  // TEXTO PEQUEÑO
  // =====================================================

  static const TextStyle small = TextStyle(
    fontSize: 12,
    height: 1.35,
    color: AppColors.textSecondary,
  );

  // =====================================================
  // TEXTO DE ERROR
  // =====================================================

  static const TextStyle error = TextStyle(
    fontSize: 14,
    color: AppColors.error,
    fontWeight: FontWeight.w500,
  );

  // =====================================================
  // TEXTO DE ÉXITO
  // =====================================================

  static const TextStyle success = TextStyle(
    fontSize: 14,
    color: AppColors.success,
    fontWeight: FontWeight.w600,
  );

  // =====================================================
  // PRODUCTOS
  // =====================================================

  static const TextStyle productName = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.1,
    color: AppColors.textPrimary,
  );

  // =====================================================
  // TEXTO GENERAL
  // =====================================================

  static const TextStyle body = TextStyle(
    fontSize: 14,
    height: 1.45,
    color: AppColors.textSecondary,
  );

  // =====================================================
  // STOCK - ETIQUETA
  // =====================================================

  static const TextStyle stockLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  // =====================================================
  // STOCK - CANTIDAD
  // =====================================================

  static const TextStyle stockValue = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.primary,
  );

  // =====================================================
  // DIÁLOGOS
  // =====================================================

  static const TextStyle dialogTitle = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: AppColors.textPrimary,
  );

  // =====================================================
  // INDICADORES (DASHBOARD)
  // =====================================================

  static const TextStyle metric = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: AppColors.textPrimary,
  );
}
