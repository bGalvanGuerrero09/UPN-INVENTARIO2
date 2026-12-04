import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../viewmodels/dashboard_viewmodel.dart';
import 'buscar.dart';
import 'dashboard.dart';
import 'ingreso.dart';
import 'login.dart';
import 'mas.dart';
import 'movimientos.dart';
import 'nuevo_producto.dart';
import 'salida.dart';

// =============================================================
// HOME: ESTRUCTURA DE NAVEGACIÓN
//
// Teléfono (< 900 px): barra inferior con 4 secciones y botón
//   central "Registrar".
// Tablet / web (>= 900 px): barra lateral (NavigationRail) con
//   el botón "Registrar" arriba.
//
// Secciones: Inicio (dashboard), Productos, Movimientos, Más.
// =============================================================

class Home extends StatefulWidget {
  final Usuario? usuario;

  const Home({
    super.key,
    this.usuario,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  static const int _inicio = 0;
  static const int _productos = 1;
  static const int _movimientos = 2;
  static const int _mas = 3;

  int _indice = _inicio;

  /// Pestañas ya abiertas. Las demás no se construyen hasta que el
  /// usuario entra, así no cargan datos ni activan la voz al iniciar.
  final Set<int> _visitadas = {_inicio};

  /// Se incrementa después de registrar algo para recrear las
  /// pestañas Productos y Movimientos con datos actualizados.
  int _version = 0;

  final DashboardViewModel _dashboardViewModel = DashboardViewModel();

  @override
  void dispose() {
    _dashboardViewModel.dispose();
    super.dispose();
  }

  // ===========================================================
  // ACCIONES
  // ===========================================================

  void _irA(int indice) {
    if (indice == _indice) return;
    setState(() {
      _indice = indice;
      _visitadas.add(indice);
    });
  }

  Future<void> _abrirPantalla(Widget pantalla) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => pantalla),
    );
    if (!mounted) return;
    _refrescarDatos();
  }

  void _refrescarDatos() {
    _dashboardViewModel.cargar(codUsuario: widget.usuario?.cod_usuario);
    setState(() => _version++);
  }

  void _nuevoProducto() => _abrirPantalla(const NuevoProducto());

  void _cerrarSesion() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const Login()),
      (route) => false,
    );
  }

  Future<void> _abrirRegistrar() async {
    final opcion = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (context) => const _PanelRegistrar(),
    );

    if (!mounted || opcion == null) return;

    switch (opcion) {
      case 'ingreso':
        await _abrirPantalla(Ingreso(usuario: widget.usuario));
      case 'salida':
        await _abrirPantalla(Salida(usuario: widget.usuario));
      case 'producto':
        _nuevoProducto();
    }
  }

  // ===========================================================
  // PÁGINAS
  // ===========================================================

  List<Widget> _paginas() {
    Widget siVisitada(int indice, Widget pagina) =>
        _visitadas.contains(indice) ? pagina : const SizedBox.shrink();

    return [
      Dashboard(
        usuario: widget.usuario,
        viewModel: _dashboardViewModel,
        onVerMovimientos: () => _irA(_movimientos),
        onVerProductos: () => _irA(_productos),
        onCerrarSesion: _cerrarSesion,
      ),
      siVisitada(_productos, Stack(
        children: [
          Buscar(key: ValueKey('buscar_$_version')),
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton.extended(
              heroTag: 'fab_nuevo_producto',
              onPressed: _nuevoProducto,
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primary,
              icon: const Icon(Icons.add),
              label: const Text('Nuevo producto'),
            ),
          ),
        ],
      )),
      siVisitada(_movimientos, Movimientos(
        key: ValueKey('movimientos_$_version'),
        usuario: widget.usuario,
      )),
      siVisitada(_mas, Mas(
        usuario: widget.usuario,
        onNuevoProducto: _nuevoProducto,
        onCerrarSesion: _cerrarSesion,
      )),
    ];
  }

  static const List<_Destino> _destinos = [
    _Destino('Inicio', Icons.dashboard_outlined, Icons.dashboard),
    _Destino('Productos', Icons.inventory_2_outlined, Icons.inventory_2),
    _Destino('Movimientos', Icons.swap_horiz, Icons.swap_horiz),
    _Destino('Más', Icons.menu, Icons.menu),
  ];

  // ===========================================================
  // BUILD
  // ===========================================================

  @override
  Widget build(BuildContext context) {
    final esAncho = MediaQuery.sizeOf(context).width >= 900;

    final contenido = IndexedStack(
      index: _indice,
      children: _paginas(),
    );

    return PopScope(
      // En Android, "atrás" vuelve a Inicio antes de salir de la app
      canPop: _indice == _inicio,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _indice = _inicio);
      },
      child: esAncho ? _layoutAncho(contenido) : _layoutTelefono(contenido),
    );
  }

  // ----------------- Teléfono -----------------

  Widget _layoutTelefono(Widget contenido) {
    return Scaffold(
      body: contenido,
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_registrar',
        tooltip: 'Registrar movimiento',
        onPressed: _abrirRegistrar,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 6,
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        color: AppColors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: const Color(0x330F172A),
        child: Row(
          children: [
            _itemBarra(_inicio),
            _itemBarra(_productos),
            const Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Registrar',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
            _itemBarra(_movimientos),
            _itemBarra(_mas),
          ],
        ),
      ),
    );
  }

  Widget _itemBarra(int indice) {
    final d = _destinos[indice];
    final activo = _indice == indice;
    final color = activo ? AppColors.primary : AppColors.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: () => _irA(indice),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
              decoration: BoxDecoration(
                color: activo
                    ? AppColors.primary.withValues(alpha: 0.12)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(activo ? d.iconoActivo : d.icono, color: color),
            ),
            const SizedBox(height: 3),
            Text(
              d.etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: activo ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------- Tablet / web -----------------

  Widget _layoutAncho(Widget contenido) {
    final extendido = MediaQuery.sizeOf(context).width >= 1200;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extendido,
            backgroundColor: AppColors.white,
            selectedIndex: _indice,
            onDestinationSelected: _irA,
            indicatorColor: AppColors.primary.withValues(alpha: 0.12),
            selectedIconTheme: const IconThemeData(color: AppColors.primary),
            selectedLabelTextStyle: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
            labelType: extendido
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: extendido
                  ? FloatingActionButton.extended(
                      heroTag: 'fab_registrar',
                      onPressed: _abrirRegistrar,
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar'),
                    )
                  : FloatingActionButton(
                      heroTag: 'fab_registrar',
                      tooltip: 'Registrar movimiento',
                      onPressed: _abrirRegistrar,
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      child: const Icon(Icons.add),
                    ),
            ),
            destinations: [
              for (final d in _destinos)
                NavigationRailDestination(
                  icon: Icon(d.icono),
                  selectedIcon: Icon(d.iconoActivo),
                  label: Text(d.etiqueta),
                ),
            ],
          ),
          const VerticalDivider(width: 1, thickness: 1),
          Expanded(child: contenido),
        ],
      ),
    );
  }
}

// =============================================================
// PANEL "REGISTRAR"
// =============================================================

class _PanelRegistrar extends StatelessWidget {
  const _PanelRegistrar();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 8, bottom: 12),
              child: Text('¿Qué quieres registrar?',
                  style: AppTextStyles.sectionTitle),
            ),
            const _OpcionRegistrar(
              valor: 'ingreso',
              titulo: 'Ingreso',
              subtitulo: 'Entrada de productos · admite dictado por voz',
              icono: Icons.south_west,
              color: AppColors.ingreso,
            ),
            const SizedBox(height: 8),
            const _OpcionRegistrar(
              valor: 'salida',
              titulo: 'Salida',
              subtitulo: 'Despacho de productos · admite dictado por voz',
              icono: Icons.north_east,
              color: AppColors.salida,
            ),
            const SizedBox(height: 8),
            const _OpcionRegistrar(
              valor: 'producto',
              titulo: 'Nuevo producto',
              subtitulo: 'Agregar un producto al catálogo',
              icono: Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcionRegistrar extends StatelessWidget {
  final String valor;
  final String titulo;
  final String subtitulo;
  final IconData icono;
  final Color color;

  const _OpcionRegistrar({
    required this.valor,
    required this.titulo,
    required this.subtitulo,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icono, color: color),
        ),
        title: Text(titulo, style: AppTextStyles.label),
        subtitle: Text(subtitulo, style: AppTextStyles.small),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pop(context, valor),
      ),
    );
  }
}

// =============================================================
// DESTINO DE NAVEGACIÓN
// =============================================================

class _Destino {
  final String etiqueta;
  final IconData icono;
  final IconData iconoActivo;

  const _Destino(this.etiqueta, this.icono, this.iconoActivo);
}
