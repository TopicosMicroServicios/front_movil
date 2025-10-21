import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/inscripcion_provider.dart';
import '../models/task_status.dart';
import '../models/group_task.dart';
import '../utils/constants.dart';

class InscripcionMonitoreoScreen extends StatefulWidget {
  final String codigoPeriodo;

  const InscripcionMonitoreoScreen({
    super.key,
    required this.codigoPeriodo,
  });

  @override
  State<InscripcionMonitoreoScreen> createState() => _InscripcionMonitoreoScreenState();
}

class _InscripcionMonitoreoScreenState extends State<InscripcionMonitoreoScreen> with TickerProviderStateMixin {
  bool mostrarEstadoFinal = false;
  late AnimationController _pulseController;
  late AnimationController _progressController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(
      begin: 0.8,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _progressAnimation = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    );
    
    _progressController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Consumer2<AuthProvider, InscripcionProvider>(
        builder: (context, authProvider, inscripcionProvider, child) {
          final taskStatuses = inscripcionProvider.taskStatuses;
          final inscripcionAsync = inscripcionProvider.inscripcionAsync;
          final hayTareasEnProceso = inscripcionProvider.hayTareasEnProceso;

          if (inscripcionAsync == null) {
            return _buildErrorView();
          }

          // Pantalla 1: Proceso en curso
          if (!mostrarEstadoFinal && hayTareasEnProceso) {
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 120,
                  floating: false,
                  pinned: true,
                  automaticallyImplyLeading: false,
                  flexibleSpace: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFFF9800), Color(0xFFFFC107)],
                      ),
                    ),
                    child: const FlexibleSpaceBar(
                      title: Text('Procesando Inscripción', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      centerTitle: false,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _buildStatusHeader(true, taskStatuses),
                        const SizedBox(height: 24),
                        _buildProgressSection(taskStatuses),
                        const SizedBox(height: 32),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              mostrarEstadoFinal = true;
                            });
                          },
                          icon: const Icon(Icons.arrow_forward),
                          label: const Text('Ver Estado'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF1976D2),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }

          // Pantalla 2: Estado final y detalle
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 120,
                floating: false,
                pinned: true,
                automaticallyImplyLeading: false,
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: hayTareasEnProceso
                          ? [const Color(0xFFFF9800), const Color(0xFFFFC107)]
                          : [const Color(0xFF4CAF50), const Color(0xFF66BB6A)],
                    ),
                  ),
                  child: FlexibleSpaceBar(
                    title: Text(
                      hayTareasEnProceso 
                          ? AppStrings.procesandoInscripcion
                          : 'Inscripción Completada',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    centerTitle: false,
                  ),
                ),
                actions: [
                  if (!hayTareasEnProceso)
                    IconButton(
                      icon: const Icon(Icons.home, color: Colors.white),
                      onPressed: () {
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                      tooltip: 'Ir al inicio',
                    ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildStatusHeader(hayTareasEnProceso, taskStatuses),
                      const SizedBox(height: 24),
                      _buildProgressSection(taskStatuses),
                      const SizedBox(height: 24),
                      _buildTasksList(taskStatuses, inscripcionAsync.groupTasks),
                      const SizedBox(height: 24),
                      if (!hayTareasEnProceso) _buildActionButtons(),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Container(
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
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Error: No hay información de inscripción',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[600],
                foregroundColor: Colors.white,
              ),
              child: const Text('Volver al inicio'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(bool hayTareasEnProceso, List<TaskStatus> taskStatuses) {
  // Inscritas: SUCCESS y sin error
  final inscritas = taskStatuses.where((t) => t.isSuccess && !(t.result != null && t.result!.error.isNotEmpty)).length;
  // Fallidas: cualquier otra cosa
  final fallidas = taskStatuses.length - inscritas - taskStatuses.where((t) => t.isPending).length;
  final total = taskStatuses.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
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
          // Icono central con animación
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: hayTareasEnProceso ? _pulseAnimation.value : 1.0,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: hayTareasEnProceso
                        ? const Color(0xFFFF9800).withOpacity(0.1)
                        : const Color(0xFF4CAF50).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    hayTareasEnProceso ? Icons.hourglass_empty : Icons.check_circle,
                    size: 48,
                    color: hayTareasEnProceso
                        ? const Color(0xFFFF9800)
                        : const Color(0xFF4CAF50),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          
          Text(
            hayTareasEnProceso
                ? 'Procesando Inscripciones...'
                : 'Proceso Completado',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          
          Text(
            hayTareasEnProceso
                ? 'Espera mientras procesamos tus inscripciones'
                : fallidas > 0
                    ? 'Proceso completado con algunas observaciones'
                    : 'Todas las inscripciones fueron procesadas exitosamente',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          
          // Estadísticas
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.check_circle,
                  label: 'Inscritas',
                  value: '$inscritas',
                  color: const Color(0xFF4CAF50),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.close,
                  label: 'Fallidas',
                  value: '$fallidas',
                  color: const Color(0xFFF44336),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.apps,
                  label: 'Total',
                  value: '$total',
                  color: const Color(0xFF2196F3),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressSection(List<TaskStatus> taskStatuses) {
    final completadas = taskStatuses.where((t) => t.isSuccess).length;
    final total = taskStatuses.length;
    final progress = total > 0 ? completadas / total : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progreso General',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4CAF50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return LinearProgressIndicator(
                value: progress * _progressAnimation.value,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  progress == 1.0 ? const Color(0xFF4CAF50) : const Color(0xFFFF9800),
                ),
                minHeight: 8,
              );
            },
          ),
          const SizedBox(height: 8),
          
          Text(
            '$completadas de $total inscripciones procesadas',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList(List<TaskStatus> taskStatuses, List<GroupTask> groupTasks) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Detalle de Inscripciones',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        
        ...taskStatuses.asMap().entries.map((entry) {
          final index = entry.key;
          final taskStatus = entry.value;
          final groupTask = index < groupTasks.length ? groupTasks[index] : null;
          
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: _TaskCard(
              taskStatus: taskStatus,
              groupTask: groupTask,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home),
            label: const Text('Volver al Inicio'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4CAF50),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () {
              final inscripcionProvider = Provider.of<InscripcionProvider>(context, listen: false);
              inscripcionProvider.verificarEstadoManual();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Actualizar Estado'),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.grey[400]!),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// Widget para las estadísticas
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Widget para cada tarea individual
class _TaskCard extends StatelessWidget {
  final TaskStatus taskStatus;
  final GroupTask? groupTask;

  const _TaskCard({
    required this.taskStatus,
    this.groupTask,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    final tieneError = (taskStatus.result != null && taskStatus.result!.error.isNotEmpty);
    final fueInscrita = taskStatus.isSuccess && !tieneError;

    if (taskStatus.isPending) {
      statusColor = const Color(0xFFFF9800);
      statusIcon = Icons.hourglass_empty;
      statusText = 'Procesando...';
    } else if (fueInscrita) {
      statusColor = const Color(0xFF4CAF50);
      statusIcon = Icons.check_circle;
      statusText = 'Inscrita';
    } else {
      statusColor = const Color(0xFFF44336);
      statusIcon = Icons.close;
      statusText = 'Fallida';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: statusColor, width: 5)),
        boxShadow: [
          BoxShadow(
            color: statusColor.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, color: statusColor, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      groupTask?.grupo ?? 'Grupo desconocido',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                if (taskStatus.result?.message != null || (taskStatus.result != null && taskStatus.result!.error.isNotEmpty)) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      (taskStatus.result != null && taskStatus.result!.error.isNotEmpty)
                        ? taskStatus.result!.error
                        : (taskStatus.result?.message ?? 'Sin mensaje'),
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                  ),
                ]
              ],
            ),
          ),
        ],
      ),
    );
  }
}