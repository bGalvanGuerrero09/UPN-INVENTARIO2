import 'inventario.dart';
import 'producto.dart';

// =============================================================
// RESUMEN DEL DASHBOARD
// =============================================================

class DashboardResumen {
  // Indicadores principales
  final int totalProductos;
  final int unidadesEnStock;
  final int productosSinStock;
  final int productosStockBajo;

  // Hoy
  final int ingresosHoy;
  final int salidasHoy;
  final int unidadesIngresadasHoy;
  final int unidadesSalidasHoy;
  final int misMovimientosHoy;

  // Últimos 30 días
  final int unidadesIngresadas30d;
  final int unidadesSalidas30d;
  final int movimientos30d;

  // Listas y series
  final List<Producto> stockBajo;
  final List<DiaMovimiento> ultimos7Dias;
  final List<ItemRanking> topSalidas;
  final List<ItemRanking> stockPorArea;
  final List<Inventario> actividadReciente;

  const DashboardResumen({
    required this.totalProductos,
    required this.unidadesEnStock,
    required this.productosSinStock,
    required this.productosStockBajo,
    required this.ingresosHoy,
    required this.salidasHoy,
    required this.unidadesIngresadasHoy,
    required this.unidadesSalidasHoy,
    required this.misMovimientosHoy,
    required this.unidadesIngresadas30d,
    required this.unidadesSalidas30d,
    required this.movimientos30d,
    required this.stockBajo,
    required this.ultimos7Dias,
    required this.topSalidas,
    required this.stockPorArea,
    required this.actividadReciente,
  });

  /// Promedio de unidades despachadas por día (últimos 30 días).
  double get promedioSalidaDiaria => unidadesSalidas30d / 30;

  /// Días que alcanzaría el stock total al ritmo de salida actual.
  /// Null si no hubo salidas en el período.
  double? get diasCobertura {
    if (promedioSalidaDiaria <= 0) return null;
    return unidadesEnStock / promedioSalidaDiaria;
  }

  bool get sinDatos => totalProductos == 0 && actividadReciente.isEmpty;
}

// =============================================================
// MOVIMIENTOS POR DÍA (GRÁFICO SEMANAL)
// =============================================================

class DiaMovimiento {
  final DateTime fecha;
  final int ingresos;
  final int salidas;

  const DiaMovimiento({
    required this.fecha,
    required this.ingresos,
    required this.salidas,
  });
}

// =============================================================
// ELEMENTO DE RANKING (BARRAS HORIZONTALES)
// =============================================================

class ItemRanking {
  final String etiqueta;
  final String detalle;
  final int valor;

  const ItemRanking({
    required this.etiqueta,
    required this.valor,
    this.detalle = '',
  });
}
