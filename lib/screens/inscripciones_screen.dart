import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/inscripciones_provider.dart';
import '../models/inscripcion_response.dart';
import '../services/inscripciones_service.dart';

class InscripcionesScreen extends StatelessWidget {
  final String registroAcademico;
  const InscripcionesScreen({Key? key, required this.registroAcademico}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InscripcionesProvider()..fetchInscripciones(registroAcademico),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mis Inscripciones'),
        ),
        body: Consumer<InscripcionesProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (provider.error != null) {
              return Center(child: Text(provider.error!));
            }
            if (provider.inscripciones.isEmpty) {
              return const Center(child: Text('No tienes inscripciones.'));
            }
            return ListView.builder(
              itemCount: provider.inscripciones.length,
              itemBuilder: (context, i) {
                final insc = provider.inscripciones[i];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ExpansionTile(
                    title: Text('Periodo: ${insc.codigoPeriodo}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Fecha: ${insc.fechaInscripcion}'),
                    children: insc.detalles.map((detalle) {
                      final grupo = detalle.grupo;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        grupo.materia.nombre,
                                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1976D2)),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        grupo.codigoGrupo,
                                        style: const TextStyle(fontSize: 13, color: Colors.grey),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 8),
                                SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    tooltip: 'Eliminar grupo',
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          title: const Text('Eliminar grupo'),
                                          content: Text('¿Seguro que deseas eliminar el grupo ${grupo.codigoGrupo}?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(ctx).pop(false),
                                              child: const Text('Cancelar'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.of(ctx).pop(true),
                                              child: const Text('Eliminar'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        final success = await InscripcionesService.eliminarGrupoDeInscripcion(
                                          insc.codigoInscripcion,
                                          grupo.codigoGrupo,
                                        );
                                        if (success) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Grupo eliminado correctamente'), backgroundColor: Colors.green),
                                          );
                                          await Provider.of<InscripcionesProvider>(context, listen: false)
                                              .fetchInscripciones(registroAcademico);
                                        } else {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            const SnackBar(content: Text('Error al eliminar grupo'), backgroundColor: Colors.red),
                                          );
                                        }
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(Icons.person, size: 16, color: Color(0xFF388E3C)),
                                SizedBox(width: 6),
                                Text(
                                  '${grupo.docente.nombre} ${grupo.docente.apellido}',
                                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.room, size: 16, color: Color(0xFF9C27B0)),
                                SizedBox(width: 6),
                                Text(
                                  grupo.aula.ubicacion,
                                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.schedule, size: 16, color: Color(0xFF1976D2)),
                                SizedBox(width: 6),
                                Text(
                                  '${grupo.horario.diasSemana.join(', ')} ${grupo.horario.horaInicio} - ${grupo.horario.horaFin}',
                                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
