class Estudiante {
  final String registroAcademico;
  final String nombre;
  final String correo;
  final String estadoAcademico;
  final String codigoCarrera;

  Estudiante({
    required this.registroAcademico,
    required this.nombre,
    required this.correo,
    required this.estadoAcademico,
    required this.codigoCarrera,
  });

  factory Estudiante.fromJson(Map<String, dynamic> json) {
    return Estudiante(
      registroAcademico: json['registro_academico'],
      nombre: json['nombre'],
      correo: json['correo'],
      estadoAcademico: json['estado_academico'],
      codigoCarrera: json['codigo_carrera'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'registro_academico': registroAcademico,
      'nombre': nombre,
      'correo': correo,
      'estado_academico': estadoAcademico,
      'codigo_carrera': codigoCarrera,
    };
  }
}