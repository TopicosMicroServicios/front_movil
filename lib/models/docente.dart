class Docente {
  final String codigo;
  final String nombre;

  Docente({
    required this.codigo,
    required this.nombre,
  });

  factory Docente.fromJson(Map<String, dynamic> json) {
    return Docente(
      codigo: json['codigo'] ?? '',
      nombre: json['nombre'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'nombre': nombre,
    };
  }
}