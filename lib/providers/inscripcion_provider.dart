import 'dart:async';
import 'package:flutter/material.dart';
import '../models/grupos_disponibles_response.dart';
import '../models/grupo_disponible.dart';
import '../models/inscripcion_async_request.dart';
import '../models/inscripcion_async_response.dart';
import '../models/task_status.dart';
import '../services/api_service.dart';
import '../exceptions/app_exception.dart';

class InscripcionProvider with ChangeNotifier {
  // Reemplazar grupo de una materia por otro
  void remplazarGrupoPorMateria(GrupoDisponible nuevoGrupo) {
    print('[LOG] Reemplazando grupo de materia ${nuevoGrupo.siglaMateria} por ${nuevoGrupo.codigoGrupo}');
    _gruposSeleccionados.removeWhere((g) => g.siglaMateria == nuevoGrupo.siglaMateria);
    _gruposSeleccionados.add(nuevoGrupo);
    _error = null;
    notifyListeners();
  }
  GruposDisponiblesResponse? _gruposResponse;
  List<GrupoDisponible> _gruposSeleccionados = [];
  bool _isLoading = false;
  bool _isInscribiendose = false;
  String? _error;
  
  // Para inscripciones asíncronas
  InscripcionAsyncResponse? _inscripcionAsync;
  List<TaskStatus> _taskStatuses = [];
  Timer? _statusTimer;
  bool _isVerificandoEstado = false;

  // Getters
  GruposDisponiblesResponse? get gruposResponse => _gruposResponse;
  List<GrupoDisponible> get gruposDisponibles => _gruposResponse?.gruposDisponibles ?? [];
  List<GrupoDisponible> get gruposSeleccionados => List.unmodifiable(_gruposSeleccionados);
  bool get isLoading => _isLoading;
  bool get isInscribiendose => _isInscribiendose;
  String? get error => _error;
  bool get hayGruposSeleccionados => _gruposSeleccionados.isNotEmpty;
  
  // Getters para inscripciones asíncronas
  InscripcionAsyncResponse? get inscripcionAsync => _inscripcionAsync;
  List<TaskStatus> get taskStatuses => List.unmodifiable(_taskStatuses);
  bool get isVerificandoEstado => _isVerificandoEstado;
  bool get hayTareasEnProceso => _taskStatuses.any((task) => task.isPending);
  bool get todasTareasCompletas => _taskStatuses.isNotEmpty && _taskStatuses.every((task) => task.isSuccess || task.isFailure);
  int get tareasExitosas => _taskStatuses.where((task) => task.isSuccess).length;
  int get tareasFallidas => _taskStatuses.where((task) => task.isFailure).length;

  // Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Cargar grupos disponibles
  Future<bool> cargarGruposDisponibles(String registroAcademico, String codigoPeriodo) async {
  print('[LOG] Iniciando carga de grupos disponibles para $registroAcademico, periodo $codigoPeriodo');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.getGruposDisponibles(registroAcademico, codigoPeriodo);
      
      if (response != null) {
        _gruposResponse = response;
        _gruposSeleccionados.clear(); // Limpiar selección anterior
        _isLoading = false;
        notifyListeners();
        print('[LOG] Grupos disponibles cargados correctamente (${_gruposResponse?.gruposDisponibles.length ?? 0})');
        return true;
      } else {
        _error = 'Error al cargar los grupos disponibles. Verifica tu conexión e inténtalo nuevamente.';
        print('[ERROR] $_error');
        throw AppException(_error!);
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        _error = 'Tiempo de espera agotado. El servidor no está respondiendo. Por favor inténtalo nuevamente.';
        print('[ERROR] $_error');
        throw AppException(_error!);
      } else if (e.toString().contains('SocketException')) {
        _error = 'No se puede conectar al servidor. Verifica tu conexión a internet.';
        print('[ERROR] $_error');
        throw AppException(_error!);
      } else {
        _error = 'Error de conexión al cargar grupos: ${e.toString().split('\n')[0]}';
        print('[ERROR] $_error');
        throw AppException(_error!, details: e.toString());
      }
    }
  }

  // Alternar selección de grupo
  void toggleGrupoSeleccion(GrupoDisponible grupo) {
    final index = _gruposSeleccionados.indexWhere((g) => g.codigoGrupo == grupo.codigoGrupo);

    print('[LOG] Intentando alternar selección para grupo ${grupo.codigoGrupo} (${grupo.siglaMateria})');
    if (index >= 0) {
      // Si ya está seleccionado, lo removemos
      _gruposSeleccionados.removeAt(index);
      print('[LOG] Grupo ${grupo.codigoGrupo} deseleccionado');
    } else {
      // Si ya hay un grupo de la misma materia seleccionado, ignorar la selección del nuevo
      final yaSeleccionadoMismaMateria = _gruposSeleccionados.any((g) => g.siglaMateria == grupo.siglaMateria);
      if (yaSeleccionadoMismaMateria) {
        // No hacer nada, simplemente no seleccionar el nuevo grupo
        print('[LOG] Ya hay un grupo seleccionado para la materia ${grupo.siglaMateria}. No se selecciona el nuevo grupo.');
        _error = null;
        notifyListeners();
        return;
      }
      // Si no está seleccionado, verificamos conflictos de horario antes de agregarlo
      if (_tieneConflictoHorario(grupo)) {
        _error = 'Este grupo tiene conflicto de horario con otro grupo seleccionado';
        print('[ERROR] $_error');
        notifyListeners();
        throw AppException(_error!);
      }
      _gruposSeleccionados.add(grupo);
      print('[LOG] Grupo ${grupo.codigoGrupo} seleccionado');
    }

    _error = null;
    notifyListeners();
  }

  // Verificar si un grupo está seleccionado
  bool isGrupoSeleccionado(GrupoDisponible grupo) {
    return _gruposSeleccionados.any((g) => g.codigoGrupo == grupo.codigoGrupo);
  }

  // Verificar conflictos de horario
  bool _tieneConflictoHorario(GrupoDisponible nuevoGrupo) {
    for (final grupoSeleccionado in _gruposSeleccionados) {
      if (_hayConflictoEntre(grupoSeleccionado, nuevoGrupo)) {
        return true;
      }
    }
    return false;
  }

  // Verificar conflicto entre dos grupos específicos
  bool _hayConflictoEntre(GrupoDisponible grupo1, GrupoDisponible grupo2) {
    // Verificar si hay días en común
    final diasComunes = grupo1.horario.dias
        .where((dia) => grupo2.horario.dias.contains(dia))
        .toList();
    
    if (diasComunes.isEmpty) return false;

    // Si hay días en común, verificar solapamiento de horarios
    final inicio1 = _parseHora(grupo1.horario.horaInicio);
    final fin1 = _parseHora(grupo1.horario.horaFin);
    final inicio2 = _parseHora(grupo2.horario.horaInicio);
    final fin2 = _parseHora(grupo2.horario.horaFin);

    // Verificar solapamiento: (inicio1 < fin2) && (inicio2 < fin1)
    return (inicio1.isBefore(fin2)) && (inicio2.isBefore(fin1));
  }

  // Parsear hora string a DateTime
  DateTime _parseHora(String horaString) {
    final parts = horaString.split(':');
    final hora = int.parse(parts[0]);
    final minuto = int.parse(parts[1]);
    return DateTime(2000, 1, 1, hora, minuto);
  }

  // Limpiar selección
  void limpiarSeleccion() {
    _gruposSeleccionados.clear();
    _error = null;
    notifyListeners();
  }

  // Realizar inscripción asíncrona
  Future<bool> realizarInscripcionAsync(String registroAcademico, String codigoPeriodo) async {
    if (_gruposSeleccionados.isEmpty) {
      _error = 'Debes seleccionar al menos un grupo';
      notifyListeners();
      return false;
    }

    _isInscribiendose = true;
    _error = null;
    _taskStatuses.clear();
    notifyListeners();

    try {
      final codigosGrupos = _gruposSeleccionados.map((g) => g.codigoGrupo).toList();
      final request = InscripcionAsyncRequest(
        registroAcademico: registroAcademico,
        codigoPeriodo: codigoPeriodo,
        grupos: codigosGrupos,
      );

      final response = await ApiService.realizarInscripcionAsync(request);
      
      if (response != null) {
        _inscripcionAsync = response;
        _isInscribiendose = false;
        
        // Inicializar task statuses con estado PENDING
        _taskStatuses = response.groupTasks.map((groupTask) => TaskStatus(
          taskId: groupTask.taskId,
          status: 'PENDING',
        )).toList();
        
        // Iniciar verificación de estado
        _iniciarVerificacionEstado();
        
        notifyListeners();
        return true;
      } else {
        _error = 'Error al realizar la inscripción';
      }
    } catch (e) {
      _error = 'Error de conexión al realizar inscripción';
      print('Error al realizar inscripción: $e');
    }

    _isInscribiendose = false;
    notifyListeners();
    return false;
  }

  // Iniciar verificación periódica del estado de las tareas
  void _iniciarVerificacionEstado() {
    if (_inscripcionAsync == null) return;
    
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _verificarEstadoTareas();
      
      // Detener el timer si todas las tareas están completas
      if (todasTareasCompletas) {
        timer.cancel();
        _isVerificandoEstado = false;
        
        // Limpiar selección después de completar
        _gruposSeleccionados.clear();
        notifyListeners();
      }
    });
    
    _isVerificandoEstado = true;
    notifyListeners();
  }

  // Verificar estado de las tareas
  Future<void> _verificarEstadoTareas() async {
    if (_inscripcionAsync == null) return;
    
    try {
      final taskIds = _inscripcionAsync!.groupTasks.map((task) => task.taskId).toList();
      final statuses = await ApiService.verificarEstadoTareas(taskIds);
      
      if (statuses != null) {
        _taskStatuses = statuses;
        notifyListeners();
      }
    } catch (e) {
      print('Error al verificar estado de tareas: $e');
    }
  }

  // Método para uso manual de verificación
  Future<void> verificarEstadoManual() async {
    await _verificarEstadoTareas();
  }

  // Calcular total de créditos seleccionados
  int get totalCreditosSeleccionados {
    return _gruposSeleccionados.fold(0, (sum, grupo) => sum + grupo.creditos);
  }

  // Limpiar datos
  void limpiarDatos() {
    _gruposResponse = null;
    _gruposSeleccionados.clear();
    _error = null;
    _inscripcionAsync = null;
    _taskStatuses.clear();
    _statusTimer?.cancel();
    _isVerificandoEstado = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    super.dispose();
  }
}