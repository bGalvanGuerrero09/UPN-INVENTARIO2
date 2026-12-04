import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'dashboard.dart';

// =============================================================
// MÁS: PERFIL Y OPCIONES SECUNDARIAS
// =============================================================

class Mas extends StatelessWidget {
  final Usuario? usuario;
  final VoidCallback onNuevoProducto;
  final VoidCallback onCerrarSesion;

  const Mas({
    super.key,
    required this.usuario,
    required this.onNuevoProducto,
    required this.onCerrarSesion,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Más', style: AppTextStyles.appBarTitle),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
            children: [
              // ----------------- Perfil -----------------
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.border,
                  ),
                  boxShadow: AppColors.cardShadow,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                      child: Text(
                        AvatarUsuario.iniciales(usuario?.dsc_usuario),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario?.dsc_usuario ?? 'Usuario',
                            style: AppTextStyles.productName,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            usuario?.cod_usuario ?? '',
                            style: AppTextStyles.small,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ----------------- Opciones -----------------
              _Grupo(
                children: [
                  ListTile(
                    leading: const Icon(Icons.add_box_outlined,
                        color: AppColors.primary),
                    title: const Text('Nuevo producto'),
                    subtitle: const Text('Registrar un producto en el catálogo'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: onNuevoProducto,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _Grupo(
                children: [
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.error),
                    title: const Text(
                      'Cerrar sesión',
                      style: TextStyle(color: AppColors.error),
                    ),
                    onTap: () => _confirmarSalida(context),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('Sistema de Inventario · v1.0.0',
                    style: AppTextStyles.small),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmarSalida(BuildContext context) async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Tendrás que ingresar tu usuario y clave otra vez.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
    if (salir == true) onCerrarSesion();
  }
}

class _Grupo extends StatelessWidget {
  final List<Widget> children;

  const _Grupo({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: Column(children: children),
      ),
    );
  }
}
