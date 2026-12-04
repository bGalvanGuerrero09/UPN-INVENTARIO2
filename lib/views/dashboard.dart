import 'package:flutter/material.dart';

import '../models/dashboard_resumen.dart';
import '../models/inventario.dart';
import '../models/producto.dart';
import '../models/usuario.dart';
import '../services/dashboard_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'widgets/dashboard_graficos.dart';

// =============================================================
// DASHBOARD (PANTALLA DE INICIO)
//
// Arriba: saludo, indicadores del día y alertas de stock.
// Al desplazarse: gráficos e indicadores del período.
// Se adapta al ancho: 1 columna en teléfono, 2 en tablet/web.
// =============================================================

class Dashboard extends StatefulWidget {
  final Usuario? usuario;
  final DashboardViewModel viewModel;
  final VoidCallback onVerMovimientos;
  final VoidCallback onVerProductos;
  final VoidCallback onCerrarSesion;

  const Dashboard({
    super.key,
    required this.usuario,
    required this.viewModel,
    required this.onVerMovimientos,
    required this.onVerProductos,
    required this.onCerrarSesion,
  });

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  DashboardViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _vm.addListener(_actualizarVista);
    if (_vm.resumen == null && !_vm.cargando) {
      _vm.cargar(codUsuario: widget.usuario?.cod_usuario);
    }
  }

  void _actualizarVista() {
    if (mounted) setState(() {});
  }

  Future<void> _recargar() =>
      _vm.cargar(codUsuario: widget.usuario?.cod_usuario);

  @override
  void dispose() {
    _vm.removeListener(_actualizarVista);
    super.dispose();
  }

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final resumen = _vm.resumen;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Inicio', style: AppTextStyles.appBarTitle),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _vm.cargando ? null : _recargar,
          ),
          _MenuUsuario(
            usuario: widget.usuario,
            onCerrarSesion: widget.onCerrarSesion,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _recargar,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;
            final esAncho = ancho >= 900;
            final padding = ancho < 600 ? 16.0 : 24.0;

            if (resumen == null) {
              return _EstadoInicial(
                cargando: _vm.cargando,
                error: _vm.error,
                onReintentar: _recargar,
              );
            }

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(padding, padding, padding, 96),
                  children: _contenido(resumen, ancho, esAncho),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================
  // CONTENIDO
  // ===========================================================

  List<Widget> _contenido(DashboardResumen r, double ancho, bool esAncho) {
    final nombre = _primerNombre(widget.usuario?.dsc_usuario);
    int orden = 0;
    Widget aparecer(Widget child) => _Aparecer(orden: orden++, child: child);

    return [
      // ------------------- Saludo -------------------
      _Cabecera(
        nombre: nombre,
        fecha: _fechaLarga(DateTime.now()),
        productos: r.totalProductos,
        unidades: r.unidadesEnStock,
        alertas: r.productosStockBajo,
      ),
      if (_vm.cargando) ...[
        const SizedBox(height: 12),
        const LinearProgressIndicator(minHeight: 2),
      ],
      if (r.sinDatos) ...[
        const SizedBox(height: 16),
        const _Aviso(
          texto: 'No hay datos para mostrar. Si esperabas ver información, '
              'revisa la conexión con el servidor y desliza hacia abajo para '
              'actualizar.',
        ),
      ],
      const SizedBox(height: 20),

      // ------------------- Indicadores de hoy -------------------
      aparecer(_GridIndicadores(
        ancho: ancho,
        tarjetas: [
          _Indicador(
            titulo: 'Ingresos hoy',
            valor: '${r.ingresosHoy}',
            detalle: '${r.unidadesIngresadasHoy} unidades',
            icono: Icons.south_west,
            color: AppColors.ingreso,
          ),
          _Indicador(
            titulo: 'Salidas hoy',
            valor: '${r.salidasHoy}',
            detalle: '${r.unidadesSalidasHoy} unidades',
            icono: Icons.north_east,
            color: AppColors.salida,
          ),
          _Indicador(
            titulo: 'Productos',
            valor: '${r.totalProductos}',
            detalle: '${r.unidadesEnStock} unidades en stock',
            icono: Icons.inventory_2_outlined,
            color: AppColors.primary,
            onTap: widget.onVerProductos,
          ),
          _Indicador(
            titulo: 'Sin stock',
            valor: '${r.productosSinStock}',
            detalle: '${r.productosStockBajo} con stock bajo',
            icono: Icons.warning_amber_rounded,
            color: r.productosSinStock > 0
                ? AppColors.error
                : AppColors.textSecondary,
            resaltar: r.productosSinStock > 0,
          ),
        ],
      )),
      const SizedBox(height: 16),

      // ------------------- Alertas + Actividad -------------------
      _Fila(
        esAncho: esAncho,
        izquierda: aparecer(_Tarjeta(
          titulo: 'Stock bajo',
          subtitulo: 'Igual o menor a ${DashboardService.umbralStockBajo} unidades',
          child: _ListaStockBajo(productos: r.stockBajo),
        )),
        derecha: aparecer(_Tarjeta(
          titulo: 'Actividad reciente',
          accion: TextButton(
            onPressed: widget.onVerMovimientos,
            child: const Text('Ver todo'),
          ),
          child: _ListaActividad(movimientos: r.actividadReciente),
        )),
      ),
      const SizedBox(height: 28),

      // ================= DEBAJO: GRÁFICOS =================
      const _TituloSeccion(
        titulo: 'Análisis',
        subtitulo: 'Desliza para ver la evolución del inventario',
      ),
      const SizedBox(height: 12),

      aparecer(_Tarjeta(
        titulo: 'Ingresos vs. salidas',
        subtitulo: 'Unidades por día, últimos 7 días',
        child: GraficoSemanal(
          dias: r.ultimos7Dias,
          altura: esAncho ? 260 : 220,
        ),
      )),
      const SizedBox(height: 16),

      _Fila(
        esAncho: esAncho,
        izquierda: aparecer(_Tarjeta(
          titulo: 'Más despachados',
          subtitulo: 'Unidades de salida, últimos 30 días',
          child: BarrasHorizontales(
            items: r.topSalidas,
            color: AppColors.salida,
            mensajeVacio: 'Sin salidas en los últimos 30 días',
          ),
        )),
        derecha: aparecer(_Tarjeta(
          titulo: 'Stock por área',
          subtitulo: 'Unidades disponibles',
          child: BarrasHorizontales(
            items: r.stockPorArea,
            color: AppColors.primary,
            mensajeVacio: 'Sin productos registrados',
          ),
        )),
      ),
      const SizedBox(height: 28),

      // ================= DEBAJO: INDICADORES DEL PERÍODO =================
      const _TituloSeccion(
        titulo: 'Indicadores',
        subtitulo: 'Últimos 30 días',
      ),
      const SizedBox(height: 12),
      aparecer(_GridIndicadores(
        ancho: ancho,
        tarjetas: [
          _Indicador(
            titulo: 'Unidades ingresadas',
            valor: '${r.unidadesIngresadas30d}',
            icono: Icons.add_box_outlined,
            color: AppColors.ingreso,
          ),
          _Indicador(
            titulo: 'Unidades despachadas',
            valor: '${r.unidadesSalidas30d}',
            icono: Icons.outbox_outlined,
            color: AppColors.salida,
          ),
          _Indicador(
            titulo: 'Salida diaria promedio',
            valor: r.promedioSalidaDiaria.toStringAsFixed(1),
            detalle: 'unidades por día',
            icono: Icons.speed,
            color: AppColors.warning,
          ),
          _Indicador(
            titulo: 'Cobertura estimada',
            valor: r.diasCobertura == null
                ? '—'
                : '${r.diasCobertura!.round()} días',
            detalle: 'al ritmo de salida actual',
            icono: Icons.event_available_outlined,
            color: AppColors.primary,
          ),
          _Indicador(
            titulo: 'Movimientos',
            valor: '${r.movimientos30d}',
            detalle: 'ingresos y salidas',
            icono: Icons.swap_horiz,
            color: AppColors.textSecondary,
            onTap: widget.onVerMovimientos,
          ),
          _Indicador(
            titulo: 'Tus movimientos hoy',
            valor: '${r.misMovimientosHoy}',
            icono: Icons.person_outline,
            color: AppColors.primary,
          ),
        ],
      )),
    ];
  }

  // ===========================================================
  // FORMATOS
  // ===========================================================

  static String _primerNombre(String? nombre) {
    if (nombre == null || nombre.trim().isEmpty) return 'Usuario';
    final p = nombre.trim().split(RegExp(r'\s+')).first.toLowerCase();
    return p[0].toUpperCase() + p.substring(1);
  }

  static String _fechaLarga(DateTime f) {
    const dias = [
      'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado', 'domingo'
    ];
    const meses = [
      'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', 'julio',
      'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    final dia = dias[f.weekday - 1];
    return '${dia[0].toUpperCase()}${dia.substring(1)}, '
        '${f.day} de ${meses[f.month - 1]}';
  }
}

// =============================================================
// ANIMACIÓN DE APARICIÓN
// Los elementos se construyen al entrar en pantalla (ListView es
// perezoso), así que los de abajo aparecen al desplazarse.
// =============================================================

class _Aparecer extends StatelessWidget {
  final int orden;
  final Widget child;

  const _Aparecer({required this.orden, required this.child});

  @override
  Widget build(BuildContext context) {
    final retraso = (orden > 4 ? 4 : orden) * 60;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 450 + retraso),
      curve: Curves.easeOutCubic,
      builder: (context, t, hijo) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: hijo,
        ),
      ),
      child: child,
    );
  }
}

// =============================================================
// DISPOSICIÓN
// =============================================================

/// Dos tarjetas lado a lado en pantallas anchas; apiladas en teléfono.
class _Fila extends StatelessWidget {
  final bool esAncho;
  final Widget izquierda;
  final Widget derecha;

  const _Fila({
    required this.esAncho,
    required this.izquierda,
    required this.derecha,
  });

  @override
  Widget build(BuildContext context) {
    if (!esAncho) {
      return Column(
        children: [izquierda, const SizedBox(height: 16), derecha],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: izquierda),
          const SizedBox(width: 16),
          Expanded(child: derecha),
        ],
      ),
    );
  }
}

/// Grilla de indicadores: 2 columnas en teléfono, 3 en tablet, 4 en web.
class _GridIndicadores extends StatelessWidget {
  final double ancho;
  final List<_Indicador> tarjetas;

  const _GridIndicadores({required this.ancho, required this.tarjetas});

  @override
  Widget build(BuildContext context) {
    final columnas = ancho < 600 ? 2 : (ancho < 900 ? 3 : 4);
    const espacio = 12.0;

    return LayoutBuilder(
      builder: (context, c) {
        final anchoTarjeta =
            (c.maxWidth - espacio * (columnas - 1)) / columnas;
        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: [
            for (final t in tarjetas)
              SizedBox(width: anchoTarjeta, child: t),
          ],
        );
      },
    );
  }
}

// =============================================================
// COMPONENTES
// =============================================================

class _Indicador extends StatelessWidget {
  final String titulo;
  final String valor;
  final String? detalle;
  final IconData icono;
  final Color color;
  final bool resaltar;
  final VoidCallback? onTap;

  const _Indicador({
    required this.titulo,
    required this.valor,
    required this.icono,
    required this.color,
    this.detalle,
    this.resaltar = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
      color: resaltar ? AppColors.errorSoft : AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: resaltar
                  ? color.withValues(alpha: 0.30)
                  : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icono, size: 18, color: color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.stockLabel,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  valor,
                  style: AppTextStyles.metric.copyWith(
                    color: resaltar ? color : AppColors.textPrimary,
                  ),
                ),
              ),
              // Siempre se reserva la línea para que las tarjetas
              // de una misma fila tengan la misma altura.
              ...[
                const SizedBox(height: 2),
                Text(
                  detalle ?? ' ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.small,
                ),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  final String titulo;
  final String? subtitulo;
  final Widget? accion;
  final Widget child;

  const _Tarjeta({
    required this.titulo,
    required this.child,
    this.subtitulo,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: AppTextStyles.sectionTitle),
                    if (subtitulo != null) ...[
                      const SizedBox(height: 2),
                      Text(subtitulo!, style: AppTextStyles.small),
                    ],
                  ],
                ),
              ),
              if (accion != null) accion!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const _TituloSeccion({required this.titulo, required this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 20,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Text(titulo, style: AppTextStyles.title.copyWith(fontSize: 20)),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: Text(subtitulo, style: AppTextStyles.subtitle),
        ),
      ],
    );
  }
}

class _ListaStockBajo extends StatelessWidget {
  final List<Producto> productos;

  const _ListaStockBajo({required this.productos});

  @override
  Widget build(BuildContext context) {
    if (productos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Row(
          children: [
            Icon(Icons.check_circle_outline, color: AppColors.success),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Todos los productos tienen stock suficiente',
                style: AppTextStyles.body,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final p in productos)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.productName.copyWith(fontSize: 14),
                      ),
                      Text(
                        p.dscArea,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.small,
                      ),
                    ],
                  ),
                ),
                _ChipStock(stock: p.stock, unidad: p.dscUnidad),
              ],
            ),
          ),
      ],
    );
  }
}

class _ChipStock extends StatelessWidget {
  final int stock;
  final String unidad;

  const _ChipStock({required this.stock, required this.unidad});

  @override
  Widget build(BuildContext context) {
    final color = stock <= 0 ? AppColors.error : AppColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        stock <= 0 ? 'Agotado' : '$stock ${unidad.toLowerCase()}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ListaActividad extends StatelessWidget {
  final List<Inventario> movimientos;

  const _ListaActividad({required this.movimientos});

  @override
  Widget build(BuildContext context) {
    if (movimientos.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Text('Aún no hay movimientos', style: AppTextStyles.body),
      );
    }

    return Column(
      children: [
        for (final m in movimientos)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                _IconoMovimiento(esIngreso: m.codTipoMovimiento == 'ING'),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.dscProducto,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.productName.copyWith(fontSize: 14),
                      ),
                      Text(
                        '${m.dscUsuario} · ${_hace(m.fchMovimiento)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.small,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${m.codTipoMovimiento == 'ING' ? '+' : '−'}${m.ctdMovimiento}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: m.codTipoMovimiento == 'ING'
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _hace(DateTime f) {
    final d = DateTime.now().difference(f);
    if (d.inMinutes < 1) return 'ahora';
    if (d.inMinutes < 60) return 'hace ${d.inMinutes} min';
    if (d.inHours < 24) return 'hace ${d.inHours} h';
    if (d.inDays < 7) return 'hace ${d.inDays} d';
    final dd = f.day.toString().padLeft(2, '0');
    final mm = f.month.toString().padLeft(2, '0');
    return '$dd/$mm/${f.year}';
  }
}

class _IconoMovimiento extends StatelessWidget {
  final bool esIngreso;

  const _IconoMovimiento({required this.esIngreso});

  @override
  Widget build(BuildContext context) {
    final color = esIngreso ? AppColors.ingreso : AppColors.salida;
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(
        esIngreso ? Icons.south_west : Icons.north_east,
        size: 18,
        color: color,
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final String texto;

  const _Aviso({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.warning, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(texto, style: AppTextStyles.body)),
        ],
      ),
    );
  }
}

class _EstadoInicial extends StatelessWidget {
  final bool cargando;
  final String? error;
  final Future<void> Function() onReintentar;

  const _EstadoInicial({
    required this.cargando,
    required this.error,
    required this.onReintentar,
  });

  @override
  Widget build(BuildContext context) {
    // ListView para que RefreshIndicator funcione también aquí
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 160),
        if (cargando || error == null)
          const Center(child: CircularProgressIndicator())
        else
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.cloud_off, size: 48, color: AppColors.textSecondary),
                const SizedBox(height: 12),
                Text(error!, textAlign: TextAlign.center, style: AppTextStyles.body),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: onReintentar,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// =============================================================
// MENÚ DEL USUARIO (AVATAR)
// =============================================================

class _MenuUsuario extends StatelessWidget {
  final Usuario? usuario;
  final VoidCallback onCerrarSesion;

  const _MenuUsuario({required this.usuario, required this.onCerrarSesion});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Cuenta',
      offset: const Offset(0, 48),
      onSelected: (v) {
        if (v == 'salir') onCerrarSesion();
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                usuario?.dsc_usuario ?? 'Usuario',
                style: AppTextStyles.label.copyWith(fontSize: 14),
              ),
              Text(usuario?.cod_usuario ?? '', style: AppTextStyles.small),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'salir',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20),
              SizedBox(width: 10),
              Text('Cerrar sesión'),
            ],
          ),
        ),
      ],
      child: AvatarUsuario(nombre: usuario?.dsc_usuario),
    );
  }
}

class AvatarUsuario extends StatelessWidget {
  final String? nombre;
  final double radio;

  const AvatarUsuario({super.key, required this.nombre, this.radio = 17});

  static String iniciales(String? nombre) {
    if (nombre == null || nombre.trim().isEmpty) return '?';
    final partes = nombre.trim().split(RegExp(r'\s+'));
    final primera = partes.first[0];
    final segunda = partes.length > 1 ? partes[1][0] : '';
    return (primera + segunda).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radio,
      backgroundColor: AppColors.primarySoft,
      child: Text(
        iniciales(nombre),
        style: TextStyle(
          fontSize: radio * 0.75,
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

// =============================================================
// CABECERA DESTACADA
// =============================================================

class _Cabecera extends StatelessWidget {
  final String nombre;
  final String fecha;
  final int productos;
  final int unidades;
  final int alertas;

  const _Cabecera({
    required this.nombre,
    required this.fecha,
    required this.productos,
    required this.unidades,
    required this.alertas,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Círculos decorativos
          Positioned(
            top: -40,
            right: -30,
            child: _circulo(150, 0.10),
          ),
          Positioned(
            bottom: -60,
            right: 70,
            child: _circulo(120, 0.07),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  fecha,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.white.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hola, $nombre',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                    color: AppColors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  alertas > 0
                      ? 'Hay $alertas producto${alertas == 1 ? '' : 's'} que necesita${alertas == 1 ? '' : 'n'} reposición.'
                      : 'Tu inventario está en orden.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pastilla(
                      icono: Icons.inventory_2_outlined,
                      texto: '$productos productos',
                    ),
                    _Pastilla(
                      icono: Icons.layers_outlined,
                      texto: '$unidades unidades',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _circulo(double tamano, double opacidad) => Container(
        width: tamano,
        height: tamano,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.white.withValues(alpha: opacidad),
        ),
      );
}

class _Pastilla extends StatelessWidget {
  final IconData icono;
  final String texto;

  const _Pastilla({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: AppColors.white),
          const SizedBox(width: 6),
          Text(
            texto,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.white,
            ),
          ),
        ],
      ),
    );
  }
}
