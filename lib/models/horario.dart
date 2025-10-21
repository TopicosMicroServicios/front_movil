class Horario {
  final String codigo;
  final List<String> dias;
  final String horaInicio;
  final String horaFin;

  Horario({
    required this.codigo,
    required this.dias,
    required this.horaInicio,
    required this.horaFin,
  });

  factory Horario.fromJson(Map<String, dynamic> json) {
    return Horario(
      codigo: json['codigo'] ?? '',
      dias: json['dias'] != null ? List<String>.from(json['dias']) : [],
      horaInicio: json['hora_inicio'] ?? '',
      horaFin: json['hora_fin'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'codigo': codigo,
      'dias': dias,
      'hora_inicio': horaInicio,
      'hora_fin': horaFin,
    };
  }

  String get diasFormateados {
    const Map<String, String> diasAbrev = {
      'Lunes': 'L',
      'Martes': 'M',
      'Miércoles': 'X',
      'Jueves': 'J',
      'Viernes': 'V',
      'Sábado': 'S',
      'Domingo': 'D',
    };
    
    return dias.map((dia) => diasAbrev[dia] ?? dia.substring(0, 1)).join('/');
  }

  String get horarioCompleto {
    return '$diasFormateados ${horaInicio.substring(0, 5)}-${horaFin.substring(0, 5)}';
  }
}