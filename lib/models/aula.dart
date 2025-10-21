class Aula {
  final String codigo;
  final String descripcion;
  final String ubicacion;
  final int capacidad;

  Aula({
    required this.codigo,
    required this.descripcion,
    required this.ubicacion,
    required this.capacidad,
  });

  factory Aula.fromJson(Map<String, dynamic> json) {
    return Aula(
      codigo: json['codigo'] ?? '',
      descripcion: json['descripcion'] ?? '',
      ubicacion: json['ubicacion'] ?? '',
      capacidad: json['capacidad'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'descripcion': descripcion,
      'ubicacion': ubicacion,
      'capacidad': capacidad,
    };
  }
}