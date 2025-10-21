import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'access_token';
  static const String _registroAcademicoKey = 'registro_academico';

  // Guardar token
  static Future<bool> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_tokenKey, token);
    } catch (e) {
      print('Error al guardar token: $e');
      return false;
    }
  }

  // Obtener token
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (e) {
      print('Error al obtener token: $e');
      return null;
    }
  }

  // Guardar registro académico
  static Future<bool> saveRegistroAcademico(String registroAcademico) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_registroAcademicoKey, registroAcademico);
    } catch (e) {
      print('Error al guardar registro académico: $e');
      return false;
    }
  }

  // Obtener registro académico
  static Future<String?> getRegistroAcademico() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_registroAcademicoKey);
    } catch (e) {
      print('Error al obtener registro académico: $e');
      return null;
    }
  }

  // Limpiar todos los datos
  static Future<bool> clearAll() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_registroAcademicoKey);
      return true;
    } catch (e) {
      print('Error al limpiar datos: $e');
      return false;
    }
  }

  // Verificar si hay una sesión activa
  static Future<bool> hasValidSession() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}