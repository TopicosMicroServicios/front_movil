import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/inscripcion_provider.dart';
import '../models/grupo_disponible.dart';
import '../utils/constants.dart';
import 'inscripcion_confirmacion_screen.dart';

class InscripcionScreen extends StatefulWidget {
  const InscripcionScreen({super.key});

  @override
  State<InscripcionScreen> createState() => _InscripcionScreenState();
}

class _InscripcionScreenState extends State<InscripcionScreen> 
    with SingleTickerProviderStateMixin {
  final String codigoPeriodo = '1-2025'; // Por ahora hardcodeado
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarGrupos();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _cargarGrupos() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final inscripcionProvider = Provider.of<InscripcionProvider>(context, listen: false);
    
    if (authProvider.estudiante != null) {
      inscripcionProvider.cargarGruposDisponibles(
        authProvider.estudiante!.registroAcademico,
        codigoPeriodo,
      ).then((_) {
        // Verificar si el widget sigue montado antes de usar el controlador
        if (mounted) {
          _animationController.forward();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          // AppBar moderno con gradiente
          SliverAppBar(
            expandedHeight: 100,
            floating: false,
            pinned: true,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1976D2),
                    Color(0xFF42A5F5),
                  ],
                ),
              ),
              child: const FlexibleSpaceBar(
                title: Text(
                  AppStrings.inscripcionesTitle,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                centerTitle: false,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: _cargarGrupos,
                tooltip: 'Actualizar',
              ),
            ],
          ),

          // Contenido principal
          SliverToBoxAdapter(
            child: Consumer2<AuthProvider, InscripcionProvider>(
              builder: (context, authProvider, inscripcionProvider, child) {
                if (inscripcionProvider.isLoading) {
                  return const SizedBox(
                    height: 400,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF1976D2)),
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Cargando grupos disponibles...',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (inscripcionProvider.error != null) {
                  return Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red[400],
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          inscripcionProvider.error!,
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _cargarGrupos,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red[600],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                final grupos = inscripcionProvider.gruposDisponibles;
                if (grupos.isEmpty) {
                  return Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay grupos disponibles',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No se encontraron grupos disponibles para el periodo $codigoPeriodo',
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      // Header con información del periodo y estadísticas
                      Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF64B5F6),
                              Color(0xFF42A5F5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.calendar_today,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Periodo: $codigoPeriodo',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            
                            Row(
                              children: [
                                Expanded(
                                  child: _StatChip(
                                    icon: Icons.groups,
                                    label: '${grupos.length}',
                                    subtitle: 'Grupos disponibles',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatChip(
                                    icon: Icons.check_circle,
                                    label: '${inscripcionProvider.gruposSeleccionados.length}',
                                    subtitle: 'Seleccionados',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _StatChip(
                                    icon: Icons.star,
                                    label: '${inscripcionProvider.totalCreditosSeleccionados}',
                                    subtitle: 'Créditos',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Lista de grupos
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: grupos.length,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemBuilder: (context, index) {
                          final grupo = grupos[index];
                          final isSeleccionado = inscripcionProvider.isGrupoSeleccionado(grupo);
                          
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(bottom: 12),
                            child: _ModernGrupoCard(
                              grupo: grupo,
                              isSeleccionado: isSeleccionado,
                              onTap: grupo.puedeInscribir ? () async {
                                final yaSeleccionadoMismaMateria = inscripcionProvider.gruposSeleccionados.any((g) => g.siglaMateria == grupo.siglaMateria);
                                if (yaSeleccionadoMismaMateria && !inscripcionProvider.isGrupoSeleccionado(grupo)) {
                                  final grupoAnterior = inscripcionProvider.gruposSeleccionados.firstWhere((g) => g.siglaMateria == grupo.siglaMateria);
                                  final confirmar = await showDialog<bool>(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('Cambiar selección de grupo'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text('Ya seleccionaste un grupo de esta materia. ¿Quieres cambiarlo?'),
                                          const SizedBox(height: 12),
                                          Text('Grupo actual:', style: TextStyle(fontWeight: FontWeight.bold)),
                                          Text('${grupoAnterior.codigoGrupo} - ${grupoAnterior.docente.nombre}\nAula: ${grupoAnterior.aula.ubicacion}\nHorario: ${grupoAnterior.horario.dias.join(', ')} ${grupoAnterior.horario.horaInicio}-${grupoAnterior.horario.horaFin}', style: TextStyle(fontSize: 13)),
                                          const SizedBox(height: 10),
                                          Text('Nuevo grupo:', style: TextStyle(fontWeight: FontWeight.bold)),
                                          Text('${grupo.codigoGrupo} - ${grupo.docente.nombre}\nAula: ${grupo.aula.ubicacion}\nHorario: ${grupo.horario.dias.join(', ')} ${grupo.horario.horaInicio}-${grupo.horario.horaFin}', style: TextStyle(fontSize: 13)),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.of(ctx).pop(false),
                                          child: const Text('Cancelar'),
                                        ),
                                        ElevatedButton(
                                          onPressed: () => Navigator.of(ctx).pop(true),
                                          child: const Text('Cambiar'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmar == true) {
                                    inscripcionProvider.remplazarGrupoPorMateria(grupo);
                                  }
                                } else {
                                  inscripcionProvider.toggleGrupoSeleccion(grupo);
                                }
                              } : null,
                            ),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 100), // Espacio para el botón flotante
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      
      // Botón de confirmación flotante
      floatingActionButton: Consumer<InscripcionProvider>(
        builder: (context, inscripcionProvider, child) {
          if (!inscripcionProvider.hayGruposSeleccionados) {
            return const SizedBox.shrink();
          }

          return Container(
            margin: const EdgeInsets.all(16),
            child: FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => InscripcionConfirmacionScreen(
                      codigoPeriodo: codigoPeriodo,
                    ),
                  ),
                );
              },
              backgroundColor: const Color(0xFF4CAF50),
              icon: const Icon(Icons.check, color: Colors.white),
              label: Text(
                'Continuar (${inscripcionProvider.gruposSeleccionados.length})',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

// Widget para las estadísticas en el header
class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Widget moderno para cada grupo
class _ModernGrupoCard extends StatelessWidget {
  final GrupoDisponible grupo;
  final bool isSeleccionado;
  final VoidCallback? onTap;

  const _ModernGrupoCard({
    required this.grupo,
    required this.isSeleccionado,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isSeleccionado
            ? Border.all(color: const Color(0xFF4CAF50), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header con materia y estado
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${grupo.siglaMateria} - ${grupo.nombreMateria}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isSeleccionado ? const Color(0xFF4CAF50) : Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Código: ${grupo.codigoGrupo}',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSeleccionado
                            ? const Color(0xFF4CAF50).withOpacity(0.1)
                            : grupo.puedeInscribir
                                ? Colors.grey[100]
                                : Colors.red[50],
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Icon(
                        isSeleccionado
                            ? Icons.check_circle
                            : grupo.puedeInscribir
                                ? Icons.circle_outlined
                                : Icons.block,
                        color: isSeleccionado
                            ? const Color(0xFF4CAF50)
                            : grupo.puedeInscribir
                                ? Colors.grey[400]
                                : Colors.red[400],
                        size: 24,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Chips de información
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _InfoChip(
                      icon: Icons.star,
                      label: '${grupo.creditos} créditos',
                      color: const Color(0xFFFF9800),
                    ),
                    _InfoChip(
                      icon: Icons.people,
                      label: '${grupo.cuposDisponibles} cupos',
                      color: grupo.cuposDisponibles > 10 
                          ? const Color(0xFF4CAF50) 
                          : const Color(0xFFFF9800),
                    ),
                    if (grupo.aula.descripcion.isNotEmpty)
                      _InfoChip(
                        icon: Icons.room,
                        label: grupo.aula.descripcion,
                        color: const Color(0xFF2196F3),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                // Información del docente
                if (grupo.docente.nombre.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.person, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            grupo.docente.nombre,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Horarios
                if (grupo.horario.dias.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 16, color: Colors.blue[600]),
                            const SizedBox(width: 8),
                            Text(
                              'Horarios',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.blue[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...grupo.horario.dias.map((dia) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '$dia: ${grupo.horario.horaInicio} - ${grupo.horario.horaFin}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )),
                      ],
                    ),
                  ),
                ],

                // Prerequisitos faltantes
                if (grupo.prerequisitosFaltantes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.warning, size: 16, color: Colors.red[600]),
                            const SizedBox(width: 8),
                            Text(
                              'Prerequisitos faltantes',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.red[700],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          grupo.prerequisitosFaltantes.join(', '),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.red[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Widget para los chips de información
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _InfoChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}