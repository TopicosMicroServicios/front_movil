import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/login_request.dart';
import '../models/login_response.dart';
import '../models/inscripcion_response.dart';
import '../models/estudiante.dart';
import '../models/grupos_disponibles_response.dart';
import '../models/inscripcion_async_request.dart';
import '../models/inscripcion_async_response.dart';
import '../models/task_status.dart';
import '../utils/constants.dart';
import '../exceptions/inscripcion_exception.dart';

class ApiService {
  // Obtener inscripciones del estudiante
  static Future<InscripcionResponse?> getInscripcionesEstudiante(String registroAcademico) async {
    final url = Uri.parse(
      '${ApiConstants.inscripcionesBaseUrl}${ApiConstants.inscripcionesEndpoint}estudiante/$registroAcademico'
    );
    print('[ApiService] GET $url');
    try {
      final response = await http.get(
        url,
        headers: ApiConstants.jsonHeaders,
      ).timeout(ApiConstants.requestTimeout);
      print('[ApiService] Response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return InscripcionResponse.fromJson(data);
      } else {
        throw InscripcionException('Error HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('[ApiService] Exception: $e');
      if (e is InscripcionException) rethrow;
      throw InscripcionException('Error al obtener inscripciones: $e');
    }
  }
  
  // Login del estudiante
  static Future<LoginResponse?> login(LoginRequest loginRequest) async {
    try {
      final url = Uri.parse('${ApiConstants.authBaseUrl}${ApiConstants.loginEndpoint}');
      final response = await http.post(
        url,
        headers: ApiConstants.jsonHeaders,
        body: jsonEncode(loginRequest.toJson()),
      ).timeout(ApiConstants.requestTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return LoginResponse.fromJson(data);
      } else {
        print('Error en login: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error en login: $e');
      return null;
    }
  }

  // Obtener datos del estudiante autenticado
  static Future<Estudiante?> getEstudianteData(String token) async {
    try {
      final url = Uri.parse('${ApiConstants.authBaseUrl}${ApiConstants.userDataEndpoint}');
      final response = await http.get(
        url,
        headers: {
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(ApiConstants.requestTimeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return Estudiante.fromJson(data);
      } else {
        print('Error al obtener datos del estudiante: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error al obtener datos del estudiante: $e');
      return null;
    }
  }

  // Obtener grupos disponibles para inscripción
  static Future<GruposDisponiblesResponse?> getGruposDisponibles(
    String registroAcademico,
    String codigoPeriodo,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConstants.gruposBaseUrl}${ApiConstants.gruposDisponiblesEndpoint}/$registroAcademico/disponibles?codigo_periodo=$codigoPeriodo'
      );
      final response = await http.get(
        url,
        headers: ApiConstants.jsonHeaders,
      ).timeout(ApiConstants.requestTimeout);

      if (response.statusCode == 200) {
        print('JSON recibido (grupos disponibles):');
        print(response.body);
        final Map<String, dynamic> data = jsonDecode(response.body);
        return GruposDisponiblesResponse.fromJson(data);
      } else {
        print('Error al obtener grupos disponibles: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error al obtener grupos disponibles: $e');
      return null;
    }
  }

  // Realizar inscripción asíncrona por grupos
  static Future<InscripcionAsyncResponse?> realizarInscripcionAsync(
    InscripcionAsyncRequest inscripcionRequest,
  ) async {
    try {
      final url = Uri.parse('${ApiConstants.inscripcionesBaseUrl}${ApiConstants.inscripcionesAsyncEndpoint}');
      final response = await http.post(
        url,
        headers: ApiConstants.jsonHeaders,
        body: jsonEncode(inscripcionRequest.toJson()),
      );

      if (response.statusCode == 200 || response.statusCode == 201 || response.statusCode == 202) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return InscripcionAsyncResponse.fromJson(data);
      } else {
        print('Error al realizar inscripción asíncrona: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error al realizar inscripción asíncrona: $e');
      return null;
    }
  }

  // Verificar estado de múltiples tareas
  static Future<List<TaskStatus>?> verificarEstadoTareas(List<String> taskIds) async {
    try {
      final url = Uri.parse('${ApiConstants.inscripcionesBaseUrl}${ApiConstants.taskStatusEndpoint}');
      final response = await http.post(
        url,
        headers: ApiConstants.jsonHeaders,
        body: jsonEncode(taskIds),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((taskData) => TaskStatus.fromJson(taskData)).toList();
      } else {
        print('Error al verificar estado de tareas: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Error al verificar estado de tareas: $e');
      return null;
    }
  }
}