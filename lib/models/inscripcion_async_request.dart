class InscripcionAsyncRequest {
  final String registroAcademico;
  final String codigoPeriodo;
  final List<String> grupos;

  InscripcionAsyncRequest({
    required this.registroAcademico,
    required this.codigoPeriodo,
    required this.grupos,
  });

  Map<String, dynamic> toJson() {
    return {
      'registro_academico': registroAcademico,
      'codigo_periodo': codigoPeriodo,
      'grupos': grupos,
    };
  }
}