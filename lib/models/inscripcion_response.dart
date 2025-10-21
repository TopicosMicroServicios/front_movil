class InscripcionResponse {
  final List<Inscripcion> inscripciones;

  InscripcionResponse({required this.inscripciones});

  factory InscripcionResponse.fromJson(Map<String, dynamic> json) {
    return InscripcionResponse(
      inscripciones: (json['inscripciones'] as List)
          .map((e) => Inscripcion.fromJson(e))
          .toList(),
    );
  }
}

class Inscripcion {
  final String codigoInscripcion;
  final String registroAcademico;
  final String codigoPeriodo;
  final String fechaInscripcion;
  final List<DetalleInscripcion> detalles;

  Inscripcion({
    required this.codigoInscripcion,
    required this.registroAcademico,
    required this.codigoPeriodo,
    required this.fechaInscripcion,
    required this.detalles,
  });

  factory Inscripcion.fromJson(Map<String, dynamic> json) {
    return Inscripcion(
      codigoInscripcion: json['codigo_inscripcion'] ?? '',
      registroAcademico: json['registro_academico'] ?? '',
      codigoPeriodo: json['codigo_periodo'] ?? '',
      fechaInscripcion: json['fecha_inscripcion'] ?? '',
      detalles: (json['detalles'] as List)
          .map((e) => DetalleInscripcion.fromJson(e))
          .toList(),
    );
  }
}

class DetalleInscripcion {
  final String codigoDetalle;
  final GrupoInscrito grupo;

  DetalleInscripcion({
    required this.codigoDetalle,
    required this.grupo,
  });

  factory DetalleInscripcion.fromJson(Map<String, dynamic> json) {
    return DetalleInscripcion(
      codigoDetalle: json['codigo_detalle'] ?? '',
      grupo: GrupoInscrito.fromJson(json['grupo']),
    );
  }
}

class GrupoInscrito {
  final String codigoGrupo;
  final String siglaMateria;
  final Materia materia;
  final String descripcion;
  final DocenteGrupo docente;
  final AulaGrupo aula;
  final HorarioGrupo horario;
  final int cupo;
  final int inscritosActuales;

  GrupoInscrito({
    required this.codigoGrupo,
    required this.siglaMateria,
    required this.materia,
    required this.descripcion,
    required this.docente,
    required this.aula,
    required this.horario,
    required this.cupo,
    required this.inscritosActuales,
  });

  factory GrupoInscrito.fromJson(Map<String, dynamic> json) {
    return GrupoInscrito(
      codigoGrupo: json['codigo_grupo'] ?? '',
      siglaMateria: json['sigla_materia'] ?? '',
      materia: Materia.fromJson(json['materia']),
      descripcion: json['descripcion'] ?? '',
      docente: DocenteGrupo.fromJson(json['docente']),
      aula: AulaGrupo.fromJson(json['aula']),
      horario: HorarioGrupo.fromJson(json['horario']),
      cupo: json['cupo'] is int ? json['cupo'] : int.tryParse(json['cupo']?.toString() ?? '0') ?? 0,
      inscritosActuales: json['inscritos_actuales'] is int ? json['inscritos_actuales'] : int.tryParse(json['inscritos_actuales']?.toString() ?? '0') ?? 0,
    );
  }
}

class Materia {
  final String sigla;
  final String nombre;
  final int creditos;
  final bool esElectiva;

  Materia({
    required this.sigla,
    required this.nombre,
    required this.creditos,
    required this.esElectiva,
  });

  factory Materia.fromJson(Map<String, dynamic> json) {
    return Materia(
      sigla: json['sigla'] ?? '',
      nombre: json['nombre'] ?? '',
      creditos: json['creditos'] is int ? json['creditos'] : int.tryParse(json['creditos']?.toString() ?? '0') ?? 0,
      esElectiva: json['es_electiva'] ?? false,
    );
  }
}

class DocenteGrupo {
  final String codigoDocente;
  final String nombre;
  final String apellido;

  DocenteGrupo({
    required this.codigoDocente,
    required this.nombre,
    required this.apellido,
  });

  factory DocenteGrupo.fromJson(Map<String, dynamic> json) {
    return DocenteGrupo(
      codigoDocente: json['codigo_docente'] ?? '',
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
    );
  }
}

class AulaGrupo {
  final String codigoAula;
  final String modulo;
  final String aula;
  final String ubicacion;

  AulaGrupo({
    required this.codigoAula,
    required this.modulo,
    required this.aula,
    required this.ubicacion,
  });

  factory AulaGrupo.fromJson(Map<String, dynamic> json) {
    return AulaGrupo(
      codigoAula: json['codigo_aula'] ?? '',
      modulo: json['modulo'] ?? '',
      aula: json['aula'] ?? '',
      ubicacion: json['ubicacion'] ?? '',
    );
  }
}

class HorarioGrupo {
  final String codigoHorario;
  final List<String> diasSemana;
  final String horaInicio;
  final String horaFin;

  HorarioGrupo({
    required this.codigoHorario,
    required this.diasSemana,
    required this.horaInicio,
    required this.horaFin,
  });

  factory HorarioGrupo.fromJson(Map<String, dynamic> json) {
    return HorarioGrupo(
      codigoHorario: json['codigo_horario'] ?? '',
      diasSemana: json['dias_semana'] != null ? List<String>.from(json['dias_semana']) : [],
      horaInicio: json['hora_inicio'] ?? '',
      horaFin: json['hora_fin'] ?? '',
    );
  }
}
