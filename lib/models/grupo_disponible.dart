import 'docente.dart';
import 'aula.dart';
import 'horario.dart';

class GrupoDisponible {
  final String codigoGrupo;
  final String siglaMateria;
  final String nombreMateria;
  final int creditos;
  final bool esElectiva;
  final String descripcion;
  final int cuposDisponibles;
  final Docente docente;
  final Aula aula;
  final Horario horario;
  final List<String> prerequisitosFaltantes;
  final bool puedeInscribir;

  GrupoDisponible({
    required this.codigoGrupo,
    required this.siglaMateria,
    required this.nombreMateria,
    required this.creditos,
    required this.esElectiva,
    required this.descripcion,
    required this.cuposDisponibles,
    required this.docente,
    required this.aula,
    required this.horario,
    required this.prerequisitosFaltantes,
    required this.puedeInscribir,
  });

  factory GrupoDisponible.fromJson(Map<String, dynamic> json) {
    return GrupoDisponible(
      codigoGrupo: json['codigo_grupo'] ?? '',
      siglaMateria: json['sigla_materia'] ?? '',
      nombreMateria: json['nombre_materia'] ?? '',
      creditos: json['creditos'] ?? 0,
      esElectiva: json['es_electiva'] ?? false,
      descripcion: json['descripcion'] ?? '',
    cuposDisponibles: json['cupos_disponibles'] is int
      ? json['cupos_disponibles']
      : int.tryParse(json['cupos_disponibles']?.toString() ?? '0') ?? 0,
      docente: json['docente'] != null ? Docente.fromJson(json['docente']) : Docente(codigo: '', nombre: ''),
      aula: json['aula'] != null ? Aula.fromJson(json['aula']) : Aula(codigo: '', descripcion: '', ubicacion: '', capacidad: 0),
      horario: json['horario'] != null ? Horario.fromJson(json['horario']) : Horario(codigo: '', dias: [], horaInicio: '', horaFin: ''),
      prerequisitosFaltantes: json['prerequisitos_faltantes'] != null ? List<String>.from(json['prerequisitos_faltantes']) : [],
      puedeInscribir: json['puede_inscribir'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo_grupo': codigoGrupo,
      'sigla_materia': siglaMateria,
      'nombre_materia': nombreMateria,
      'creditos': creditos,
      'es_electiva': esElectiva,
      'descripcion': descripcion,
      'cupos_disponibles': cuposDisponibles,
      'docente': docente.toJson(),
      'aula': aula.toJson(),
      'horario': horario.toJson(),
      'prerequisitos_faltantes': prerequisitosFaltantes,
      'puede_inscribir': puedeInscribir,
    };
  }
}