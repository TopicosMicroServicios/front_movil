class LoginRequest {
  final String registroAcademico;
  final String contrasena;

  LoginRequest({
    required this.registroAcademico,
    required this.contrasena,
  });

  Map<String, dynamic> toJson() {
    return {
      'registro_academico': registroAcademico,
      'contrasena': contrasena,
    };
  }
}