import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../exceptions/inscripcion_exception.dart';

class InscripcionesService {
  static Future<bool> eliminarGrupoDeInscripcion(String codigoInscripcion, String codigoGrupo) async {
    final url = Uri.parse(
      '${ApiConstants.inscripcionesBaseUrl}${ApiConstants.inscripcionesEndpoint}$codigoInscripcion/grupos/$codigoGrupo'
    );
    print('[InscripcionesService] DELETE $url');
    try {
      final response = await http.delete(
        url,
        headers: ApiConstants.jsonHeaders,
      ).timeout(ApiConstants.requestTimeout);
      print('[InscripcionesService] Response: ${response.statusCode} - ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'SUCCESS') {
          return true;
        } else {
          throw InscripcionException(data['error'] ?? 'Error desconocido al eliminar grupo');
        }
      } else {
        throw InscripcionException('Error HTTP ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('[InscripcionesService] Exception: $e');
      if (e is InscripcionException) rethrow;
      throw InscripcionException('Error al eliminar grupo: $e');
    }
  }
}
