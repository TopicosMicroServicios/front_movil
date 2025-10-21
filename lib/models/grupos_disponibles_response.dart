import 'estudiante_grupos.dart';
import 'grupo_disponible.dart';

class GruposDisponiblesResponse {
  final EstudianteGrupos estudiante;
  final String periodo;
  final List<dynamic> materiasInscritasActual;
  final List<dynamic> materiasAprobadas;
  final List<GrupoDisponible> gruposDisponibles;
  final int totalGruposDisponibles;
  final int gruposConPrerrequisitosCumplidos;
  final String nota;

  GruposDisponiblesResponse({
    required this.estudiante,
    required this.periodo,
    required this.materiasInscritasActual,
    required this.materiasAprobadas,
    required this.gruposDisponibles,
    required this.totalGruposDisponibles,
    required this.gruposConPrerrequisitosCumplidos,
    required this.nota,
  });

  factory GruposDisponiblesResponse.fromJson(Map<String, dynamic> json) {
    return GruposDisponiblesResponse(
      estudiante: json['estudiante'] != null ? EstudianteGrupos.fromJson(json['estudiante']) : EstudianteGrupos(registroAcademico: '', nombre: '', apellido: '', codigoCarrera: '', estadoAcademico: ''),
      periodo: json['periodo'] ?? '',
      materiasInscritasActual: json['materias_inscritas_actual'] ?? [],
      materiasAprobadas: json['materias_aprobadas'] ?? [],
      gruposDisponibles: (json['grupos_disponibles'] as List? ?? []).map((grupo) => GrupoDisponible.fromJson(grupo)).toList(),
      totalGruposDisponibles: json['total_grupos_disponibles'] ?? 0,
      gruposConPrerrequisitosCumplidos: json['grupos_con_prerequisitos_cumplidos'] ?? 0,
      nota: json['info_microservicios']?['nota'] ?? 'Sin información adicional',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estudiante': estudiante.toJson(),
      'periodo': periodo,
      'materias_inscritas_actual': materiasInscritasActual,
      'materias_aprobadas': materiasAprobadas,
      'grupos_disponibles': gruposDisponibles.map((grupo) => grupo.toJson()).toList(),
      'total_grupos_disponibles': totalGruposDisponibles,
      'grupos_con_prerequisitos_cumplidos': gruposConPrerrequisitosCumplidos,
      'nota': nota,
    };
  }
}