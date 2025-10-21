# Sistema de Inscripción de Materias (Flutter)

## Descripción
Esta aplicación permite a estudiantes consultar, seleccionar y gestionar la inscripción a grupos de materias universitarias. Incluye validaciones de cupo, conflictos de horario, historial de inscripciones, y manejo robusto de errores y feedback visual.

## Características principales
- **Login de estudiante**: Autenticación y carga de datos personales.
- **Consulta de grupos disponibles**: Visualización de materias y grupos ofertados para el periodo.
- **Selección de grupos**: Solo se puede seleccionar un grupo por materia. Se valida conflicto de horario y cupo.
- **Cambio de grupo**: Si ya tienes un grupo seleccionado de una materia, puedes cambiarlo con confirmación y comparación visual.
- **Inscripción asíncrona**: El proceso de inscripción muestra el progreso y el estado de cada grupo (inscrito/fallido/conflicto).
- **Historial de inscripciones**: Consulta y elimina inscripciones previas.
- **Feedback visual**: Mensajes claros, colores, íconos y diálogos para cada acción y error.
- **Logging y excepciones personalizadas**: Toda la lógica clave y errores quedan registrados y gestionados de forma robusta.

## Estructura del proyecto
- `lib/screens/` — Pantallas principales (login, inscripción, monitoreo, historial, home, etc.)
- `lib/providers/` — Providers para gestión de estado (inscripción, historial, auth)
- `lib/models/` — Modelos de datos (grupo, materia, docente, horario, etc.)
- `lib/services/` — Servicios de API y lógica de negocio
- `lib/exceptions/` — Excepciones personalizadas
- `lib/utils/` — Utilidades y constantes

## Instalación y ejecución
1. Clona el repositorio y navega al directorio del proyecto.
2. Ejecuta `flutter pub get` para instalar dependencias.
3. Configura los endpoints y constantes en `lib/utils/constants.dart` según tu backend.
4. Ejecuta la app:
   ```sh
   flutter run
   ```

## Flujo de uso
1. **Login**: Ingresa con tu registro académico.
2. **Selecciona grupos**: Elige solo un grupo por materia. Si intentas seleccionar otro, se te pedirá confirmación y verás la comparación.
3. **Confirma inscripción**: Revisa el resumen y confirma. El sistema validará cupos y horarios.
4. **Monitorea el proceso**: Verás el estado de cada grupo (inscrito, fallido, conflicto) y el progreso general.
5. **Consulta historial**: Accede a tus inscripciones previas y elimina grupos si lo deseas.

## Validaciones y reglas
- No puedes seleccionar más de un grupo por materia.
- No puedes seleccionar grupos con conflicto de horario.
- El sistema muestra mensajes claros ante cualquier error o restricción.
- El historial permite eliminar inscripciones previas.

## Personalización
- Puedes modificar colores, textos y validaciones en los archivos de `lib/screens/` y `lib/providers/`.
- Los endpoints y headers de API están en `lib/utils/constants.dart`.

## Soporte y contacto
Para dudas o mejoras, contacta al equipo de desarrollo o abre un issue en el repositorio.
# Sistema de Inscripciones - App Flutter

Una aplicación Flutter para gestionar inscripciones de estudiantes, conectada a un backend con API REST.

## Características

- 🔐 **Autenticación**: Login seguro con registro académico y contraseña
- 👤 **Perfil de usuario**: Visualización de datos del estudiante
- 💾 **Almacenamiento local**: Persistencia de sesión con SharedPreferences
- 🏗️ **Arquitectura organizada**: Estructura de carpetas clara y modular
- 🎨 **UI/UX moderno**: Interfaz intuitiva con Material Design 3

## Estructura del Proyecto

```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── models/                   # Modelos de datos
│   ├── estudiante.dart
│   ├── login_request.dart
│   ├── login_response.dart
│   └── models.dart
├── services/                 # Servicios de API y almacenamiento
│   ├── api_service.dart
│   └── storage_service.dart
├── providers/                # Gestión de estado con Provider
│   └── auth_provider.dart
├── screens/                  # Pantallas de la aplicación
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   └── home_screen.dart
├── widgets/                  # Widgets reutilizables (vacío por el momento)
└── utils/                    # Utilidades y constantes
    └── constants.dart
```

## API Endpoints

La aplicación consume los siguientes endpoints:

### Login
```bash
POST http://localhost:8000/auth/login-estudiante
Content-Type: application/json

{
  "registro_academico": "RA0001",
  "contrasena": "1234567"
}
```

**Respuesta:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer"
}
```

### Datos del Estudiante
```bash
GET http://localhost:8000/auth/me
Authorization: Bearer <token>
```

**Respuesta:**
```json
{
  "registro_academico": "RA0001",
  "nombre": "Jorge Rojas",
  "correo": "jorge.rojas@uagrm.edu.bo",
  "estado_academico": "REGULAR",
  "codigo_carrera": "INF187"
}
```

## Instalación y Configuración

### Prerrequisitos
- Flutter SDK (versión 3.9.2 o superior)
- Dart SDK
- Android Studio / VS Code
- Emulador Android o dispositivo físico

### Pasos de instalación

1. **Clonar el repositorio**
   ```bash
   git clone <repository-url>
   cd inscripcion
   ```

2. **Instalar dependencias**
   ```bash
   flutter pub get
   ```

3. **Configurar la API**
   - Asegúrate de que el backend esté ejecutándose en `http://localhost:8000`
   - Si necesitas cambiar la URL, modifica la constante en `lib/utils/constants.dart`:
   ```dart
   static const String baseUrl = 'http://tu-servidor:puerto';
   ```

4. **Para dispositivos físicos (Android)**
   - Habilita la conexión a localhost usando adb:
   ```bash
   adb reverse tcp:8000 tcp:8000
   ```

5. **Ejecutar la aplicación**
   ```bash
   flutter run
   ```

## Dependencias Principales

- **http**: ^1.1.0 - Para peticiones HTTP a la API
- **shared_preferences**: ^2.2.2 - Almacenamiento local de datos
- **provider**: ^6.1.1 - Gestión de estado reactivo

## Uso de la Aplicación

1. **Pantalla de Login**
   - Ingresa tu registro académico (ej: RA0001)
   - Ingresa tu contraseña
   - Presiona "Iniciar Sesión"

2. **Pantalla Principal**
   - Visualiza tu información académica
   - Accede a opciones del menú (en desarrollo)
   - Utiliza el menú superior para actualizar datos o cerrar sesión

3. **Persistencia de Sesión**
   - La aplicación recuerda tu sesión
   - Al abrir nuevamente, te llevará directamente a la pantalla principal si hay una sesión válida

## Funcionalidades Futuras

- 📚 Gestión de inscripciones a materias
- 📊 Historial de inscripciones
- 📅 Consulta de horarios
- 🔔 Notificaciones push
- 📱 Modo offline

## Desarrollo

### Comandos útiles

```bash
# Ejecutar en modo debug
flutter run

# Compilar para release
flutter build apk

# Análisis de código
flutter analyze

# Formatear código
flutter format lib/

# Ejecutar tests
flutter test
```

### Configuración adicional para desarrollo

Para desarrollo local, puedes usar estas credenciales de prueba:
- **Registro Académico**: RA0001
- **Contraseña**: 1234567

## Arquitectura

La aplicación sigue una arquitectura limpia con separación de responsabilidades:

- **Modelos**: Clases para representar datos
- **Servicios**: Lógica de negocio y comunicación con APIs
- **Providers**: Gestión de estado global
- **Pantallas**: Interfaz de usuario
- **Utilidades**: Constantes y funciones auxiliares

## Contribuir

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commit tus cambios (`git commit -am 'Agregar nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Crea un Pull Request

## Licencia

Este proyecto está bajo la Licencia MIT - ver el archivo [LICENSE](LICENSE) para detalles.
