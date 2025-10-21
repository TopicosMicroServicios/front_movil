import 'package:flutter/material.dart';
import '../models/inscripcion_response.dart';
import '../services/api_service.dart';
import '../exceptions/inscripcion_exception.dart';

class InscripcionesProvider with ChangeNotifier {
  List<Inscripcion> _inscripciones = [];
  bool _isLoading = false;
  String? _error;

  List<Inscripcion> get inscripciones => _inscripciones;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchInscripciones(String registroAcademico) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final response = await ApiService.getInscripcionesEstudiante(registroAcademico);
      if (response != null) {
        _inscripciones = response.inscripciones;
      } else {
        _error = 'No se pudo obtener las inscripciones.';
        print('[InscripcionesProvider] Error: $_error');
      }
    } on InscripcionException catch (e) {
      _error = e.message;
      print('[InscripcionesProvider] InscripcionException: $_error');
    } catch (e) {
      _error = 'Error inesperado: $e';
      print('[InscripcionesProvider] Exception: $_error');
    }
    _isLoading = false;
    notifyListeners();
  }
}
