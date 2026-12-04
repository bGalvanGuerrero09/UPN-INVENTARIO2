import 'package:flutter/material.dart';
import 'home.dart';
import '../viewmodels/login_viewmodel.dart';
import '../models/usuario.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  // =========================
  // CONTROLADORES
  // =========================

  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController claveController = TextEditingController();

  // =========================
  // VIEW MODEL
  // =========================

  final LoginViewModel _viewModel = LoginViewModel();

  // Mostrar / ocultar contraseña
  bool ocultarClave = true;

  @override
  void initState() {
    super.initState();

    // Escuchamos los cambios del ViewModel
    _viewModel.addListener(_actualizarVista);
  }

  // =========================
  // ACTUALIZAR VISTA
  // =========================

  void _actualizarVista() {
    if (mounted) {
      setState(() {});
    }
  }

  // =========================
  // INICIAR SESIÓN
  // =========================

  Future<void> iniciarSesion() async {
    String usuario = usuarioController.text.trim();
    String clave = claveController.text.trim();

    // Validar campos
    if (usuario.isEmpty || clave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por favor, completa todos los campos',
          ),
          backgroundColor: AppColors.salida,
        ),
      );
      return;
    }

    try {
      // La View llama al ViewModel.
      // El ViewModel se encarga de llamar al LoginService.
      final loginCorrecto = await _viewModel.iniciarSesion(
        usuario,
        clave,
      );

      if (!mounted) return;

      if (loginCorrecto) {
        // Obtenemos el usuario desde el ViewModel
        final Usuario? usuarioLogueado =
            _viewModel.usuarioLogueado;

        if (usuarioLogueado != null) {
          // Ir al menú principal pasando el usuario logueado
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Home(
                usuario: usuarioLogueado,
              ),
            ),
          );
        }
      } else {
        // Credenciales incorrectas
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Usuario o contraseña incorrectos',
            ),
            backgroundColor: AppColors.salida,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Error de conexión con el servidor',
          ),
          backgroundColor: AppColors.salida,
        ),
      );
    }
  }

  // =========================
  // DISEÑO
  // =========================

  @override
  Widget build(BuildContext context) {
    final cargando = _viewModel.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // =========================
          // FONDO DECORATIVO
          // =========================
          Positioned(
            top: -140,
            right: -100,
            child: _CirculoDecorativo(
              tamano: 340,
              color: AppColors.primary.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -120,
            child: _CirculoDecorativo(
              tamano: 300,
              color: AppColors.ingreso.withValues(alpha: 0.08),
            ),
          ),

          // =========================
          // CONTENIDO
          // =========================
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      // ----- Logo -----
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.inventory_2_rounded,
                          color: AppColors.white,
                          size: 38,
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ----- Título -----
                      const Text(
                        'Bienvenido',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ingresa para gestionar tu inventario',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subtitle,
                      ),

                      const SizedBox(height: 28),

                      // ----- Tarjeta del formulario -----
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                          boxShadow: AppColors.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text('Usuario', style: AppTextStyles.label),
                            const SizedBox(height: 8),
                            TextField(
                              controller: usuarioController,
                              enabled: !cargando,
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.characters,
                              decoration: const InputDecoration(
                                hintText: 'Tu código de usuario',
                                prefixIcon: Icon(Icons.person_outline_rounded),
                              ),
                            ),

                            const SizedBox(height: 18),

                            const Text('Contraseña', style: AppTextStyles.label),
                            const SizedBox(height: 8),
                            TextField(
                              controller: claveController,
                              enabled: !cargando,
                              obscureText: ocultarClave,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) {
                                if (!cargando) iniciarSesion();
                              },
                              decoration: InputDecoration(
                                hintText: 'Tu contraseña',
                                prefixIcon: const Icon(Icons.lock_outline_rounded),
                                suffixIcon: IconButton(
                                  tooltip: ocultarClave
                                      ? 'Mostrar contraseña'
                                      : 'Ocultar contraseña',
                                  icon: Icon(
                                    ocultarClave
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      ocultarClave = !ocultarClave;
                                    });
                                  },
                                ),
                              ),
                            ),

                            const SizedBox(height: 26),

                            // ----- Botón -----
                            SizedBox(
                              height: 54,
                              child: ElevatedButton(
                                onPressed: cargando ? null : iniciarSesion,
                                child: cargando
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.4,
                                        ),
                                      )
                                    : const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Ingresar',
                                            style: AppTextStyles.button,
                                          ),
                                          SizedBox(width: 8),
                                          Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 28),

                      // ----- Pie -----
                      const Text(
                        '© 2026 Sistema de Inventario',
                        style: AppTextStyles.small,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // LIBERAR CONTROLADORES
  // =========================

  @override
  void dispose() {
    _viewModel.removeListener(_actualizarVista);
    _viewModel.dispose();

    usuarioController.dispose();
    claveController.dispose();

    super.dispose();
  }
}

// =========================
// CÍRCULO DECORATIVO DE FONDO
// =========================

class _CirculoDecorativo extends StatelessWidget {
  final double tamano;
  final Color color;

  const _CirculoDecorativo({
    required this.tamano,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
