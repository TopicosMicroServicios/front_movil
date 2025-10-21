class ApiConstants {
  // Configuración de la API - Auth
  static String get authBaseUrl {
    // En web, usar localhost; en Android emulador, usar 10.0.2.2; en iOS emulador usar localhost
    return _isWeb() 
        ? 'http://localhost:8000' 
        : 'http://10.0.2.2:8000';
  }
  
  static const String loginEndpoint = '/auth/login-estudiante';
  static const String userDataEndpoint = '/auth/me';
  
  // Configuración de la API - Inscripciones
  static String get gruposBaseUrl {
    return _isWeb() 
        ? 'http://localhost:8001' 
        : 'http://10.0.2.2:8001';
  }
  
  static String get inscripcionesBaseUrl {
    return _isWeb() 
        ? 'http://localhost:8003' 
        : 'http://10.0.2.2:8003';
  }
  
  // Función interna para detectar si estamos en web
  static bool _isWeb() {
    try {
      return identical(0, 0.0); // Esto es true solo en plataforma web
    } catch (_) {
      return false;
    }
  }

  // Endpoints de inscripciones
  static const String gruposDisponiblesEndpoint = '/grupos/estudiante';
  static const String inscripcionesEndpoint = '/api/v1/inscripciones/';
  static const String inscripcionesAsyncEndpoint = '/api/v1/queue/inscripciones/async-by-groups';
  static const String taskStatusEndpoint = '/api/v1/queue/tasks/status/multiple';
  
  // Headers comunes
  static const Map<String, String> jsonHeaders = {
    'Content-Type': 'application/json',
    'accept': 'application/json',
  };
  
  // Timeout para las peticiones
  static const Duration requestTimeout = Duration(seconds: 30);
}

class AppStrings {
  // Textos de la aplicación
  static const String appTitle = 'Sistema de Inscripciones';
  static const String loginTitle = 'Iniciar Sesión';
  static const String registroAcademicoLabel = 'Registro Académico';
  static const String contrasenaLabel = 'Contraseña';
  static const String loginButton = 'Iniciar Sesión';
  static const String logoutButton = 'Cerrar Sesión';
  static const String welcomeMessage = '¡Bienvenido!';
  static const String loadingMessage = 'Cargando...';
  
  // Textos de inscripciones
  static const String inscripcionesTitle = 'Inscripciones';
  static const String gruposDisponiblesTitle = 'Grupos Disponibles';
  static const String seleccionarGruposTitle = 'Seleccionar Grupos';
  static const String inscribirseButton = 'Inscribirse';
  static const String gruposSeleccionados = 'Grupos Seleccionados';
  static const String confirmarInscripcion = 'Confirmar Inscripción';
  static const String inscripcionExitosa = 'Inscripción realizada exitosamente';
  static const String procesandoInscripcion = 'Procesando inscripción...';
  static const String verificandoEstado = 'Verificando estado de inscripción...';
  static const String inscripcionEnCola = 'Inscripción en cola de procesamiento';
  static const String algunosGruposFallaron = 'Algunos grupos no pudieron ser inscritos';
  
  // Mensajes de error
  static const String loginError = 'Error al iniciar sesión. Verifica tus credenciales.';
  static const String connectionError = 'Error de conexión. Verifica tu conexión a internet.';
  static const String genericError = 'Ha ocurrido un error inesperado.';
  static const String inscripcionError = 'Error al realizar la inscripción. Inténtalo nuevamente.';
  static const String gruposError = 'Error al cargar los grupos disponibles.';
  
  // Validaciones
  static const String registroAcademicoRequired = 'Por favor ingresa tu registro académico';
  static const String contrasenaRequired = 'Por favor ingresa tu contraseña';
  static const String gruposRequired = 'Debes seleccionar al menos un grupo';
}