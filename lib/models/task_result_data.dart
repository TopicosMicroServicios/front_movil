class TaskResultData {
  final String codigoInscripcion;
  final String codigoDetalle;
  final String grupo;
  final String fechaInscripcion;

  TaskResultData({
    required this.codigoInscripcion,
    required this.codigoDetalle,
    required this.grupo,
    required this.fechaInscripcion,
  });

  factory TaskResultData.fromJson(Map<String, dynamic> json) {
    return TaskResultData(
      codigoInscripcion: json['codigo_inscripcion'] ?? '',
      codigoDetalle: json['codigo_detalle'] ?? '',
      grupo: json['grupo'] ?? '',
      fechaInscripcion: json['fecha_inscripcion'] ?? '',
    );
  }
}