import 'package:flutter_test/flutter_test.dart';
import 'package:inventariofinal/models/inventario.dart';
import 'package:inventariofinal/models/producto.dart';
import 'package:inventariofinal/services/dashboard_service.dart';

Producto _producto(String cod, String nombre, int stock, String area) =>
    Producto(
      codProducto: cod,
      nombre: nombre,
      codUnidad: 'PAQ',
      dscUnidad: 'Paquete',
      codArea: area,
      dscArea: area,
      ubicacion: '',
      stock: stock,
    );

Inventario _mov(String cod, String tipo, int ctd, DateTime fecha,
        {String usuario = 'BGALVAN'}) =>
    Inventario(
      codProducto: cod,
      dscProducto: 'Producto $cod',
      codUnidad: 'PAQ',
      dscUnidad: 'Paquete',
      codArea: 'A',
      dscArea: 'A',
      dscUbicacion: '',
      codTipoMovimiento: tipo,
      dscTipo: tipo,
      fchMovimiento: fecha,
      ctdMovimiento: ctd,
      codUsuario: usuario,
      dscUsuario: usuario,
    );

void main() {
  final ahora = DateTime(2026, 11, 27, 15, 0);

  test('calcula indicadores, alertas y series', () {
    final r = DashboardService.calcular(
      ahora: ahora,
      codUsuario: 'BGALVAN',
      productos: [
        _producto('P1', 'Paracetamol', 120, 'General'),
        _producto('P2', 'Ibuprofeno', 5, 'Laboratorio'),
        _producto('P3', 'Epamin', 0, 'Emergencia'),
      ],
      movimientos: [
        _mov('P1', 'ING', 100, DateTime(2026, 11, 27, 9)),
        _mov('P1', 'SAL', 20, DateTime(2026, 11, 27, 10)),
        _mov('P2', 'SAL', 7, DateTime(2026, 11, 25, 8), usuario: 'AVEGA'),
        _mov('P3', 'SAL', 50, DateTime(2026, 9, 1)), // fuera de 30 días
      ],
    );

    expect(r.totalProductos, 3);
    expect(r.unidadesEnStock, 125);
    expect(r.productosSinStock, 1);
    expect(r.productosStockBajo, 2);
    expect(r.stockBajo.first.codProducto, 'P3');

    expect(r.ingresosHoy, 1);
    expect(r.salidasHoy, 1);
    expect(r.unidadesIngresadasHoy, 100);
    expect(r.unidadesSalidasHoy, 20);
    expect(r.misMovimientosHoy, 2);

    expect(r.unidadesSalidas30d, 27);
    expect(r.movimientos30d, 3);

    expect(r.ultimos7Dias.length, 7);
    expect(r.ultimos7Dias.last.ingresos, 100);
    expect(r.ultimos7Dias.last.salidas, 20);

    expect(r.topSalidas.first.valor, 20);
    expect(r.stockPorArea.first.etiqueta, 'General');
    expect(r.actividadReciente.first.ctdMovimiento, 20);
  });

  test('sin datos no falla', () {
    final r = DashboardService.calcular(
      ahora: ahora,
      productos: const [],
      movimientos: const [],
    );

    expect(r.sinDatos, isTrue);
    expect(r.diasCobertura, isNull);
    expect(r.ultimos7Dias.length, 7);
  });
}
