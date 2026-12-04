import '../models/dashboard_resumen.dart';
import '../models/inventario.dart';
import '../models/producto.dart';
import 'inventario_service.dart';
import 'producto_service.dart';

// =============================================================
// DASHBOARD SERVICE
//
// Por ahora calcula el resumen en la app a partir de los
// endpoints existentes (ListarProducto y ListarInventario).
// Cuando exista un endpoint /Dashboard/Resumen en la API,
// solo hay que cambiar obtenerResumen(); la vista no cambia.
// =============================================================

class DashboardService {
  /// Stock igual o menor a este valor se considera "bajo".
  /// Reemplazar por un stock mínimo por producto cuando exista en BD.
  static const int umbralStockBajo = 10;

  static Future<DashboardResumen> obtenerResumen({
    String? codUsuario,
  }) async {
    final resultados = await Future.wait([
      ProductoService.obtenerProductos(),
      InventarioService.obtenerMovimientos(),
    ]);

    return calcular(
      productos: resultados[0] as List<Producto>,
      movimientos: resultados[1] as List<Inventario>,
      codUsuario: codUsuario,
      ahora: DateTime.now(),
    );
  }

  // ===========================================================
  // CÁLCULO (función pura, fácil de probar)
  // ===========================================================

  static DashboardResumen calcular({
    required List<Producto> productos,
    required List<Inventario> movimientos,
    required DateTime ahora,
    String? codUsuario,
  }) {
    final hoy = DateTime(ahora.year, ahora.month, ahora.day);
    final inicio30d = hoy.subtract(const Duration(days: 29));

    bool esIngreso(Inventario m) => m.codTipoMovimiento == 'ING';
    bool esSalida(Inventario m) => m.codTipoMovimiento == 'SAL';
    DateTime dia(DateTime f) => DateTime(f.year, f.month, f.day);

    // ---------------------------------------------------------
    // STOCK
    // ---------------------------------------------------------

    final unidadesEnStock =
        productos.fold<int>(0, (s, p) => s + (p.stock > 0 ? p.stock : 0));

    final sinStock = productos.where((p) => p.stock <= 0).length;

    final bajos = productos
        .where((p) => p.stock <= umbralStockBajo)
        .toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));

    // ---------------------------------------------------------
    // HOY
    // ---------------------------------------------------------

    final movHoy =
        movimientos.where((m) => dia(m.fchMovimiento) == hoy).toList();

    final ingHoy = movHoy.where(esIngreso).toList();
    final salHoy = movHoy.where(esSalida).toList();

    final misHoy = (codUsuario == null || codUsuario.isEmpty)
        ? 0
        : movHoy.where((m) => m.codUsuario == codUsuario).length;

    // ---------------------------------------------------------
    // ÚLTIMOS 30 DÍAS
    // ---------------------------------------------------------

    final mov30d = movimientos
        .where((m) => !dia(m.fchMovimiento).isBefore(inicio30d))
        .toList();

    int sumar(Iterable<Inventario> l) =>
        l.fold<int>(0, (s, m) => s + m.ctdMovimiento);

    // ---------------------------------------------------------
    // ÚLTIMOS 7 DÍAS (GRÁFICO)
    // ---------------------------------------------------------

    final semana = <DiaMovimiento>[];
    for (int i = 6; i >= 0; i--) {
      final d = hoy.subtract(Duration(days: i));
      final delDia = movimientos.where((m) => dia(m.fchMovimiento) == d);
      semana.add(
        DiaMovimiento(
          fecha: d,
          ingresos: sumar(delDia.where(esIngreso)),
          salidas: sumar(delDia.where(esSalida)),
        ),
      );
    }

    // ---------------------------------------------------------
    // TOP PRODUCTOS CON MÁS SALIDAS (30 DÍAS)
    // ---------------------------------------------------------

    final salidasPorProducto = <String, ItemRanking>{};
    for (final m in mov30d.where(esSalida)) {
      final actual = salidasPorProducto[m.codProducto];
      salidasPorProducto[m.codProducto] = ItemRanking(
        etiqueta: m.dscProducto,
        detalle: m.dscUnidad,
        valor: (actual?.valor ?? 0) + m.ctdMovimiento,
      );
    }
    final topSalidas = salidasPorProducto.values.toList()
      ..sort((a, b) => b.valor.compareTo(a.valor));

    // ---------------------------------------------------------
    // STOCK POR ÁREA
    // ---------------------------------------------------------

    final porArea = <String, int>{};
    for (final p in productos) {
      final area = p.dscArea.isEmpty ? 'Sin área' : p.dscArea;
      porArea[area] = (porArea[area] ?? 0) + (p.stock > 0 ? p.stock : 0);
    }
    final stockPorArea = porArea.entries
        .map((e) => ItemRanking(etiqueta: e.key, valor: e.value))
        .toList()
      ..sort((a, b) => b.valor.compareTo(a.valor));

    // ---------------------------------------------------------
    // ACTIVIDAD RECIENTE
    // ---------------------------------------------------------

    final recientes = [...movimientos]
      ..sort((a, b) => b.fchMovimiento.compareTo(a.fchMovimiento));

    return DashboardResumen(
      totalProductos: productos.length,
      unidadesEnStock: unidadesEnStock,
      productosSinStock: sinStock,
      productosStockBajo: bajos.length,
      ingresosHoy: ingHoy.length,
      salidasHoy: salHoy.length,
      unidadesIngresadasHoy: sumar(ingHoy),
      unidadesSalidasHoy: sumar(salHoy),
      misMovimientosHoy: misHoy,
      unidadesIngresadas30d: sumar(mov30d.where(esIngreso)),
      unidadesSalidas30d: sumar(mov30d.where(esSalida)),
      movimientos30d: mov30d.length,
      stockBajo: bajos.take(5).toList(),
      ultimos7Dias: semana,
      topSalidas: topSalidas.take(5).toList(),
      stockPorArea: stockPorArea,
      actividadReciente: recientes.take(6).toList(),
    );
  }
}
