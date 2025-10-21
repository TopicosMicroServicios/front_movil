class EstudianteGrupos {
  final String registroAcademico;
  final String nombre;
  final String apellido;
  final String codigoCarrera;
  final String estadoAcademico;

  EstudianteGrupos({
    required this.registroAcademico,
    required this.nombre,
    required this.apellido,
    required this.codigoCarrera,
    required this.estadoAcademico,
  });

  factory EstudianteGrupos.fromJson(Map<String, dynamic> json) {
    return EstudianteGrupos(
      registroAcademico: json['registro_academico'] ?? '',
      nombre: json['nombre'] ?? '',
      apellido: json['apellido'] ?? '',
      codigoCarrera: json['codigo_carrera'] ?? '',
      estadoAcademico: json['estado_academico'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registro_academico': registroAcademico,
      'nombre': nombre,
      'apellido': apellido,
      'codigo_carrera': codigoCarrera,
      'estado_academico': estadoAcademico,
    };
  }

  String get nombreCompleto => '$nombre $apellido';
}