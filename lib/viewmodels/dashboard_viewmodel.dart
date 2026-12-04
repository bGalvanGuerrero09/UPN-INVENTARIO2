import 'package:flutter/material.dart';

import '../models/dashboard_resumen.dart';
import '../services/dashboard_service.dart';

class DashboardViewModel with ChangeNotifier {
  DashboardResumen? _resumen;
  bool _cargando = false;
  String? _error;

  DashboardResumen? get resumen => _resumen;
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargar({String? codUsuario}) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _resumen = await DashboardService.obtenerResumen(
        codUsuario: codUsuario,
      );
    } catch (e) {
      _error = 'No se pudo cargar el resumen. Intenta de nuevo.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
