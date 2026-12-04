import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/dashboard_resumen.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

// =============================================================
// GRÁFICO DE BARRAS: INGRESOS VS SALIDAS (ÚLTIMOS 7 DÍAS)
// Dibujado con CustomPaint para no agregar dependencias.
// =============================================================

class GraficoSemanal extends StatelessWidget {
  final List<DiaMovimiento> dias;
  final double altura;

  const GraficoSemanal({
    super.key,
    required this.dias,
    this.altura = 220,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
          builder: (context, progreso, _) {
            return SizedBox(
              height: altura,
              width: double.infinity,
              child: CustomPaint(
                painter: _GraficoSemanalPainter(
                  dias: dias,
                  progreso: progreso,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        const Row(
          children: [
            LeyendaColor(color: AppColors.ingreso, texto: 'Ingresos'),
            SizedBox(width: 16),
            LeyendaColor(color: AppColors.salida, texto: 'Salidas'),
          ],
        ),
      ],
    );
  }
}

class _GraficoSemanalPainter extends CustomPainter {
  final List<DiaMovimiento> dias;
  final double progreso;

  _GraficoSemanalPainter({
    required this.dias,
    required this.progreso,
  });

  static const _diasSemana = ['Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];

  @override
  void paint(Canvas canvas, Size size) {
    if (dias.isEmpty) return;

    const izquierda = 36.0;
    const abajo = 34.0;
    const arriba = 8.0;

    final ancho = size.width - izquierda;
    final alto = size.height - abajo - arriba;

    final maximoDatos = dias.fold<int>(
      0,
      (m, d) => math.max(m, math.max(d.ingresos, d.salidas)),
    );
    final maximo = _escalaRedonda(maximoDatos);

    // ----- Líneas guía y etiquetas del eje Y -----
    final guia = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;

    const divisiones = 4;
    for (int i = 0; i <= divisiones; i++) {
      final y = arriba + alto - (alto * i / divisiones);
      canvas.drawLine(Offset(izquierda, y), Offset(size.width, y), guia);

      final valor = (maximo * i / divisiones).round();
      _texto(
        canvas,
        _formatoCorto(valor),
        Offset(0, y - 7),
        ancho: izquierda - 6,
        alinear: TextAlign.right,
      );
    }

    // ----- Barras -----
    final grupo = ancho / dias.length;
    final anchoBarra = math.min(grupo * 0.28, 18.0);

    final pIngreso = Paint()..color = AppColors.ingreso;
    final pSalida = Paint()..color = AppColors.salida;

    for (int i = 0; i < dias.length; i++) {
      final d = dias[i];
      final centro = izquierda + grupo * i + grupo / 2;

      _barra(
        canvas,
        x: centro - anchoBarra - 2,
        ancho: anchoBarra,
        base: arriba + alto,
        altura: alto * (d.ingresos / maximo) * progreso,
        paint: pIngreso,
      );
      _barra(
        canvas,
        x: centro + 2,
        ancho: anchoBarra,
        base: arriba + alto,
        altura: alto * (d.salidas / maximo) * progreso,
        paint: pSalida,
      );

      // Etiqueta del día
      _texto(
        canvas,
        _diasSemana[d.fecha.weekday - 1],
        Offset(centro - grupo / 2, arriba + alto + 6),
        ancho: grupo,
        alinear: TextAlign.center,
      );
      _texto(
        canvas,
        '${d.fecha.day}',
        Offset(centro - grupo / 2, arriba + alto + 19),
        ancho: grupo,
        alinear: TextAlign.center,
      );
    }
  }

  void _barra(
    Canvas canvas, {
    required double x,
    required double ancho,
    required double base,
    required double altura,
    required Paint paint,
  }) {
    if (altura <= 0) return;
    final rect = RRect.fromRectAndCorners(
      Rect.fromLTWH(x, base - altura, ancho, altura),
      topLeft: const Radius.circular(4),
      topRight: const Radius.circular(4),
    );
    canvas.drawRRect(rect, paint);
  }

  void _texto(
    Canvas canvas,
    String texto,
    Offset posicion, {
    required double ancho,
    TextAlign alinear = TextAlign.left,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: texto,
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
      textAlign: alinear,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(minWidth: ancho, maxWidth: ancho);
    tp.paint(canvas, posicion);
  }

  /// Redondea el máximo a una escala legible (10, 20, 50, 100, 200, 500...).
  static int _escalaRedonda(int valor) {
    if (valor <= 0) return 10;
    final magnitud = math.pow(10, (math.log(valor) / math.ln10).floor()).toInt();
    for (final f in [1, 2, 5, 10]) {
      if (valor <= f * magnitud) return f * magnitud;
    }
    return 10 * magnitud;
  }

  static String _formatoCorto(int v) {
    if (v >= 1000) {
      final k = v / 1000;
      return '${k == k.roundToDouble() ? k.toInt() : k.toStringAsFixed(1)}k';
    }
    return '$v';
  }

  @override
  bool shouldRepaint(covariant _GraficoSemanalPainter old) =>
      old.progreso != progreso || old.dias != dias;
}

// =============================================================
// BARRAS HORIZONTALES (RANKINGS)
// =============================================================

class BarrasHorizontales extends StatelessWidget {
  final List<ItemRanking> items;
  final Color color;
  final String sufijo;
  final String mensajeVacio;

  const BarrasHorizontales({
    super.key,
    required this.items,
    required this.color,
    this.sufijo = '',
    this.mensajeVacio = 'Sin datos en este período',
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text(mensajeVacio, style: AppTextStyles.body)),
      );
    }

    final maximo = items.fold<int>(1, (m, e) => math.max(m, e.valor));

    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.etiqueta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${item.valor}$sufijo',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: item.valor / maximo),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, valor, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: valor,
                      minHeight: 8,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.12),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// =============================================================
// LEYENDA
// =============================================================

class LeyendaColor extends StatelessWidget {
  final Color color;
  final String texto;

  const LeyendaColor({super.key, required this.color, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(texto, style: AppTextStyles.small),
      ],
    );
  }
}
