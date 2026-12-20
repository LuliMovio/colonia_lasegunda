// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/estadisticas.dart';
import '../services/api_client.dart';
import '../services/estadisticas_service.dart';

class EstadisticasScreen extends StatefulWidget {
  const EstadisticasScreen({super.key});

  @override
  State<EstadisticasScreen> createState() => _EstadisticasScreenState();
}

class _EstadisticasScreenState extends State<EstadisticasScreen> {
  final _service = EstadisticasService.instance;
  late Future<Estadisticas> _future;

  @override
  void initState() {
    super.initState();
    _future = _service.obtener();
  }

  void _recargar() {
    setState(() => _future = _service.obtener());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D5B),
        foregroundColor: Colors.white,
        title: const Text('Estadísticas'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: _recargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFF6F8F7),
        child: FutureBuilder<Estadisticas>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final mensaje = snapshot.error is ApiException
                  ? (snapshot.error as ApiException).message
                  : 'No se pudieron cargar las estadísticas.';
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 44, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(mensaje, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      OutlinedButton(onPressed: _recargar, child: const Text('Reintentar')),
                    ],
                  ),
                ),
              );
            }

            final datos = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async => _recargar(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _Encabezado(datos: datos),
                  const SizedBox(height: 20),
                  const _TituloSeccion('Resumen general'),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columnas = constraints.maxWidth >= 1000
                          ? 4
                          : constraints.maxWidth >= 620
                              ? 2
                              : 2;
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: columnas,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 118,
                        children: [
                          _StatCard(
                            icono: Icons.child_care_outlined,
                            etiqueta: 'Colonos',
                            valor: datos.get('colonos'),
                            color: const Color(0xFF2E7D5B),
                          ),
                          _StatCard(
                            icono: Icons.family_restroom_outlined,
                            etiqueta: 'Responsables',
                            valor: datos.get('responsables'),
                            color: const Color(0xFF3A6EA5),
                          ),
                          _StatCard(
                            icono: Icons.badge_outlined,
                            etiqueta: 'Personal activo',
                            valor: datos.get('personalActivo'),
                            color: const Color(0xFF8A5A2B),
                          ),
                          _StatCard(
                            icono: Icons.groups_outlined,
                            etiqueta: 'Grupos',
                            valor: datos.get('grupos'),
                            color: const Color(0xFF7A4E8A),
                          ),
                          _StatCard(
                            icono: Icons.directions_bus_outlined,
                            etiqueta: 'Recorridos',
                            valor: datos.get('recorridosActivos'),
                            color: const Color(0xFFB04A4A),
                          ),
                          _StatCard(
                            icono: Icons.local_shipping_outlined,
                            etiqueta: 'Vehículos',
                            valor: datos.get('vehiculosActivos'),
                            color: const Color(0xFF2E7D5B),
                          ),
                          _StatCard(
                            icono: Icons.place_outlined,
                            etiqueta: 'Paradas',
                            valor: datos.get('paradas'),
                            color: const Color(0xFF3A6EA5),
                          ),
                          _StatCard(
                            icono: Icons.map_outlined,
                            etiqueta: 'Zonas',
                            valor: datos.get('zonas'),
                            color: const Color(0xFF7A4E8A),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 22),
                  const _TituloSeccion('Personal por rol'),
                  const SizedBox(height: 12),
                  _Panel(
                    child: datos.personalPorRol.isEmpty
                        ? const Text(
                            'No hay personal activo asignado a roles.',
                            style: TextStyle(color: Colors.grey),
                          )
                        : Column(
                            children: datos.personalPorRol.map((item) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(child: Text(_nombreRol(item.rol))),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2E7D5B).withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${item.cantidad}',
                                        style: const TextStyle(
                                          color: Color(0xFF2E7D5B),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                  const SizedBox(height: 22),
                  const _TituloSeccion('Jornada de hoy'),
                  const SizedBox(height: 12),
                  _Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FilaResumen(
                          icono: Icons.check_circle_outline,
                          etiqueta: 'Asistencia de colonos',
                          valor: '${datos.asistenciaHoy.total} registros',
                        ),
                        if (datos.asistenciaHoy.porEstado.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 32, top: 4, bottom: 8),
                            child: Wrap(
                              spacing: 6,
                              children: datos.asistenciaHoy.porEstado.entries.map((e) {
                                return Chip(
                                  label: Text(
                                    '${e.key}: ${e.value}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                );
                              }).toList(),
                            ),
                          ),
                        _FilaResumen(
                          icono: Icons.person_outline,
                          etiqueta: 'Asistencia del personal',
                          valor: '${datos.asistenciaPersonalHoy.total} registros',
                        ),
                        if (datos.asistenciaPersonalHoy.porEstado.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(left: 32, top: 4, bottom: 8),
                            child: Wrap(
                              spacing: 6,
                              children: datos.asistenciaPersonalHoy.porEstado.entries.map((e) {
                                return Chip(
                                  label: Text(
                                    '${e.key}: ${e.value}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                );
                              }).toList(),
                            ),
                          ),
                        const Divider(height: 20),
                        _FilaResumen(
                          icono: Icons.route_outlined,
                          etiqueta: 'Recorridos programados',
                          valor: '${datos.transporte('recorridosProgramados')}',
                        ),
                        _FilaResumen(
                          icono: Icons.people_outline,
                          etiqueta: 'Pasajeros transportados',
                          valor: '${datos.transporte('pasajeros')}',
                        ),
                        _FilaResumen(
                          icono: Icons.event_note_outlined,
                          etiqueta: 'Eventos de transporte',
                          valor: '${datos.transporte('eventos')}',
                        ),
                        const Divider(height: 20),
                        _FilaResumen(
                          icono: Icons.warning_amber_outlined,
                          etiqueta: 'Alertas pendientes',
                          valor: '${datos.alertasPendientes}',
                        ),
                        _FilaResumen(
                          icono: Icons.mail_outline,
                          etiqueta: 'Solicitudes familiares pendientes',
                          valor: '${datos.solicitudesPendientes}',
                        ),
                        _FilaResumen(
                          icono: Icons.swap_horiz_outlined,
                          etiqueta: 'Reemplazos registrados hoy',
                          valor: '${datos.reemplazosHoy}',
                        ),
                        _FilaResumen(
                          icono: Icons.notes_outlined,
                          etiqueta: 'Actividades registradas hoy',
                          valor: '${datos.actividadesHoy}',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const _TituloSeccion('Informes virtuales'),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Espacio reservado para los informes que vamos a desarrollar en detalle.',
                      style: TextStyle(color: Colors.grey[700], fontSize: 13),
                    ),
                  ),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columnas = constraints.maxWidth >= 900 ? 3 : 1;
                      return GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: columnas,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 110,
                        children: const [
                          _InformeCard(
                            icono: Icons.assignment_outlined,
                            titulo: 'Informe de asistencia',
                          ),
                          _InformeCard(
                            icono: Icons.directions_bus_outlined,
                            titulo: 'Informe de transporte',
                          ),
                          _InformeCard(
                            icono: Icons.report_problem_outlined,
                            titulo: 'Informe de incidencias',
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  static String _nombreRol(String rol) {
    switch (rol) {
      case 'ADMINISTRATIVO':
        return 'Administrativo';
      case 'COORDINADOR':
        return 'Coordinador';
      case 'PROFESOR':
        return 'Profesor';
      case 'DIRECTOR':
        return 'Director';
      case 'CHOFER':
        return 'Chofer';
      default:
        return rol;
    }
  }
}

class _TituloSeccion extends StatelessWidget {
  final String texto;

  const _TituloSeccion(this.texto);

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1F3D33),
          ),
    );
  }
}

class _Panel extends StatelessWidget {
  final Widget child;

  const _Panel({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE3E8E5)),
      ),
      color: Colors.white,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class _Encabezado extends StatelessWidget {
  final Estadisticas datos;

  const _Encabezado({required this.datos});

  @override
  Widget build(BuildContext context) {
    final temporada = datos.temporada;
    final nombre = temporada?.nombre ?? 'Sin temporada activa';
    final periodo = temporada != null &&
            temporada.fechaInicio != null &&
            temporada.fechaFin != null
        ? '${temporada.fechaInicio} al ${temporada.fechaFin}'
        : 'Cargá una temporada para ver el período';

    return Card(
      elevation: 0,
      color: const Color(0xFF2E7D5B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.insights_outlined, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nombre,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(periodo, style: const TextStyle(color: Color(0xFFDCEBE3))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Actualizado: ${_hora(datos.generadoEn)}',
              style: const TextStyle(color: Color(0xFFDCEBE3), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  static String _hora(String? valor) {
    if (valor == null) return '-';
    final fecha = DateTime.tryParse(valor);
    if (fecha == null) return valor;
    final local = fecha.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final int valor;
  final Color color;

  const _StatCard({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE3E8E5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: color, size: 22),
            const Spacer(),
            Text(
              '$valor',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1F3D33),
                  ),
            ),
            Text(etiqueta, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String valor;

  const _FilaResumen({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icono, size: 18, color: const Color(0xFF2E7D5B)),
          const SizedBox(width: 10),
          Expanded(child: Text(etiqueta)),
          Text(valor, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _InformeCard extends StatelessWidget {
  final IconData icono;
  final String titulo;

  const _InformeCard({required this.icono, required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFE3E8E5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: Colors.grey[600], size: 20),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Próximamente',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              titulo,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
