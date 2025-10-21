import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../models/login_request.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  Estudiante? _estudiante;
  String? _token;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  Estudiante? get estudiante => _estudiante;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  // Inicializar - verificar si hay una sesión guardada
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final hasSession = await StorageService.hasValidSession();
      if (hasSession) {
        final savedToken = await StorageService.getToken();
        if (savedToken != null) {
          final estudianteData = await ApiService.getEstudianteData(savedToken);
          if (estudianteData != null) {
            _token = savedToken;
            _estudiante = estudianteData;
            _isAuthenticated = true;
          } else {
            // Token expirado o inválido, limpiar datos
            await StorageService.clearAll();
          }
        }
      }
    } catch (e) {
      print('Error al inicializar auth: $e');
      await StorageService.clearAll();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Login
  Future<bool> login(String registroAcademico, String contrasena) async {
    _isLoading = true;
    notifyListeners();

    try {
      final loginRequest = LoginRequest(
        registroAcademico: registroAcademico,
        contrasena: contrasena,
      );

      final loginResponse = await ApiService.login(loginRequest);
      
      if (loginResponse != null) {
        // Obtener datos del estudiante
        final estudianteData = await ApiService.getEstudianteData(loginResponse.accessToken);
        
        if (estudianteData != null) {
          // Guardar datos localmente
          await StorageService.saveToken(loginResponse.accessToken);
          await StorageService.saveRegistroAcademico(registroAcademico);
          
          // Actualizar estado
          _token = loginResponse.accessToken;
          _estudiante = estudianteData;
          _isAuthenticated = true;
          
          _isLoading = false;
          notifyListeners();
          return true;
        }
      }
    } catch (e) {
      print('Error en login: $e');
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  // Logout
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await StorageService.clearAll();
      _token = null;
      _estudiante = null;
      _isAuthenticated = false;
    } catch (e) {
      print('Error en logout: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Refrescar datos del estudiante
  Future<void> refreshEstudianteData() async {
    if (_token != null) {
      try {
        final estudianteData = await ApiService.getEstudianteData(_token!);
        if (estudianteData != null) {
          _estudiante = estudianteData;
          notifyListeners();
        }
      } catch (e) {
        print('Error al refrescar datos del estudiante: $e');
      }
    }
  }
}