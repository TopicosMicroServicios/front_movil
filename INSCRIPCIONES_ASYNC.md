# Sistema de Inscripciones Asíncronas - Documentación

## 🚀 Funcionalidades Implementadas

### ✅ Autenticación
- Login con registro académico y contraseña
- Persistencia de sesión con tokens JWT
- Manejo automático de expiración de tokens

### ✅ Visualización de Grupos Disponibles
- Consulta de grupos disponibles por periodo académico
- Información detallada de cada grupo:
  - Materia (código y nombre)
  - Docente asignado
  - Horarios de clases
  - Aula y ubicación
  - Cupos disponibles
  - Prerequisitos faltantes
- Filtrado automático de grupos disponibles para inscripción

### ✅ Sistema de Inscripciones Asíncronas
- Inscripción simultánea a múltiples grupos
- Procesamiento asíncrono por colas
- Monitoreo en tiempo real del estado de cada inscripción
- Detección automática de conflictos de horario
- Validación de prerequisitos

## 🏗️ Arquitectura del Sistema

### Modelos de Datos

#### Estudiante
```dart
class Estudiante {
  final String registroAcademico;
  final String nombre;
  final String correo;
  final String estadoAcademico;
  final String codigoCarrera;
}
```

#### EstudianteGrupos (para respuesta de grupos disponibles)
```dart
class EstudianteGrupos {
  final String registroAcademico;
  final String nombre;
  final String apellido;
  final String codigoCarrera;
  final String estadoAcademico;
}
```

#### GrupoDisponible
```dart
class GrupoDisponible {
  final String codigoGrupo;
  final String siglaMateria;
  final String nombreMateria;
  final int creditos;
  final bool esElectiva;
  final String descripcion;
  final int cuposDisponibles;
  final Docente docente;
  final Aula aula;
  final Horario horario;
  final List<String> prerequisitosFaltantes;
  final bool puedeInscribir;
}
```

### API Endpoints Consumidos

#### 1. Grupos Disponibles
- **URL**: `GET /grupos/estudiante/{registro_academico}/disponibles?codigo_periodo={periodo}`
- **Ejemplo**: `http://10.0.2.2:8001/grupos/estudiante/RA0001/disponibles?codigo_periodo=1-2025`
- **Respuesta**: Lista de grupos disponibles con toda la información detallada

#### 2. Inscripción Asíncrona
- **URL**: `POST /api/v1/queue/inscripciones/async-by-groups`
- **Ejemplo**: `http://10.0.2.2:8003/api/v1/queue/inscripciones/async-by-groups`
- **Body**:
```json
{
  "registro_academico": "RA0001",
  "codigo_periodo": "1-2025",
  "grupos": ["G1MAT207", "G1INF220"]
}
```
- **Respuesta**: ID de tarea principal y lista de tareas por grupo

#### 3. Estado de Tareas
- **URL**: `POST /api/v1/queue/tasks/status/multiple`
- **Ejemplo**: `http://10.0.2.2:8003/api/v1/queue/tasks/status/multiple`
- **Body**: Array de task_ids
- **Respuesta**: Estado actual de cada tarea

## 🔄 Flujo de Inscripción

### 1. Selección de Grupos
1. El estudiante navega a "Inscripciones"
2. Se cargan automáticamente los grupos disponibles para el periodo actual
3. El estudiante puede seleccionar/deseleccionar grupos
4. Sistema valida conflictos de horario en tiempo real
5. Muestra total de créditos seleccionados

### 2. Confirmación
1. El estudiante revisa los grupos seleccionados
2. Ve información detallada de cada grupo
3. Confirma la inscripción

### 3. Procesamiento Asíncrono
1. Se envía la solicitud de inscripción asíncrona
2. El sistema devuelve un ID de tarea principal y sub-tareas por grupo
3. Se inicia el monitoreo automático cada 2 segundos

### 4. Monitoreo en Tiempo Real
1. Pantalla de monitoreo muestra el progreso de cada grupo
2. Estados posibles:
   - **PENDING**: En cola/procesando
   - **SUCCESS**: Inscripción exitosa
   - **FAILURE**: Error en la inscripción
   - **REVOKED**: Cancelada
3. Información detallada de errores si los hay
4. Códigos de inscripción y detalle para grupos exitosos

### 5. Finalización
1. Cuando todas las tareas terminan, se muestra resumen final
2. Contador de grupos exitosos vs fallidos
3. Opción para finalizar y volver al menú principal

## 🛡️ Validaciones y Seguridad

### Validaciones del Cliente
- ✅ Selección mínima de un grupo
- ✅ Detección de conflictos de horario
- ✅ Verificación de prerequisitos
- ✅ Validación de cupos disponibles

### Validaciones del Servidor
- ✅ Autenticación con JWT
- ✅ Validación de periodo académico activo
- ✅ Verificación de estado académico del estudiante
- ✅ Control de concurrencia para cupos
- ✅ Validación de prerequisitos en tiempo real

## 📱 Pantallas de la Aplicación

### 1. Login Screen
- Campos: Registro Académico y Contraseña
- Validación de formulario
- Manejo de errores de autenticación
- Persistencia de sesión

### 2. Home Screen
- Información del estudiante autenticado
- Menú de opciones (Inscripciones, Historial, Horarios)
- Opción de logout
- Actualización de datos del perfil

### 3. Inscripción Screen
- Lista de grupos disponibles con filtros
- Información detallada de cada grupo
- Selección múltiple con validación de conflictos
- Contador de créditos seleccionados
- Búsqueda y filtrado (futuro)

### 4. Confirmación Screen
- Resumen de grupos seleccionados
- Información detallada por grupo
- Total de créditos
- Botones de confirmar/cancelar

### 5. Monitoreo Screen
- Progreso en tiempo real de cada inscripción
- Estados visuales por grupo
- Información de errores detallada
- Códigos de inscripción para grupos exitosos
- Actualización automática cada 2 segundos

## 🔧 Configuración y Deployment

### URLs de API
```dart
// Configurables en lib/utils/constants.dart
static const String authBaseUrl = 'http://10.0.2.2:8000';      // Auth service
static const String gruposBaseUrl = 'http://10.0.2.2:8001';    // Groups service  
static const String inscripcionesBaseUrl = 'http://10.0.2.2:8003'; // Inscriptions service
```

### Para Emulador Android
- Las URLs usan `10.0.2.2` que mapea a localhost del host
- Para dispositivo físico, cambiar por la IP real del servidor

### Para iOS Simulator
- Cambiar `10.0.2.2` por `127.0.0.1` o `localhost`

## 🚀 Características Técnicas

### State Management
- **Provider**: Gestión reactiva del estado
- **AuthProvider**: Manejo de autenticación y sesión
- **InscripcionProvider**: Estado de inscripciones y monitoreo

### Persistencia Local
- **SharedPreferences**: Almacenamiento de tokens y datos de sesión
- **Limpieza automática**: En logout y errores de autenticación

### Networking
- **HTTP**: Cliente HTTP nativo de Flutter
- **JSON Serialization**: Conversión manual con factory constructors
- **Error Handling**: Manejo robusto de errores de red y parsing

### UI/UX
- **Material Design 3**: Interfaz moderna y consistente
- **Responsive Design**: Adaptable a diferentes tamaños de pantalla
- **Loading States**: Indicadores de carga y progreso
- **Error States**: Mensajes de error claros y accionables

## 🔄 Próximas Funcionalidades

### En Desarrollo
- [ ] Historial de inscripciones
- [ ] Consulta de horarios personalizados
- [ ] Notificaciones push para cambios de estado
- [ ] Búsqueda y filtros avanzados
- [ ] Modo offline con sincronización

### Mejoras Planificadas
- [ ] Cache de datos para mejor rendimiento
- [ ] Animaciones y transiciones mejoradas
- [ ] Soporte para múltiples periodos académicos
- [ ] Exportación de horarios a calendario
- [ ] Integración con sistemas de pago (si aplica)

## 🐛 Debugging y Troubleshooting

### Errores Comunes

#### 1. Error de Parsing JSON
```
Error: type 'Null' is not a subtype of type 'String'
```
**Solución**: Verificar que todos los campos requeridos estén presentes en la respuesta de la API y usar tipos nullable cuando sea necesario.

#### 2. Error de Conexión
```
Error de conexión. Verifica tu conexión a internet.
```
**Solución**: 
- Verificar URLs de API en constants.dart
- Confirmar que los servicios estén ejecutándose
- Para Android físico: ejecutar `adb reverse tcp:8000 tcp:8000` (para cada puerto)

#### 3. Token Expirado
```
Error al obtener datos del estudiante
```
**Solución**: El sistema limpia automáticamente tokens expirados y redirige al login.

### Logs de Debug
Los logs se imprimen en consola con información detallada de:
- Peticiones HTTP y respuestas
- Estados de tareas de inscripción
- Errores de parsing y validación
- Cambios de estado en providers

### Testing
```bash
# Ejecutar tests
flutter test

# Análisis de código
flutter analyze

# Compilar para debug
flutter build apk --debug
```

## 📊 Monitoreo de Performance

### Métricas Importantes
- **Tiempo de carga**: Grupos disponibles < 3s
- **Tiempo de respuesta**: Inscripción asíncrona < 1s
- **Frecuencia de polling**: Estado de tareas cada 2s
- **Memoria**: Liberación automática de timers y resources

### Optimizaciones Implementadas
- ✅ Cancelación automática de timers al salir de pantallas
- ✅ Dispose de providers para evitar memory leaks
- ✅ Lazy loading de datos pesados
- ✅ Cache temporal de grupos disponibles
- ✅ Debounce en búsquedas (futuro)

---

## 📞 Soporte

Para reportar bugs o solicitar nuevas funcionalidades, contactar al equipo de desarrollo con la siguiente información:
- Versión de la aplicación
- Dispositivo y OS version
- Pasos para reproducir el problema
- Logs de error (si los hay)
- Screenshots o videos del problema