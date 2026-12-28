import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../services/incidencia_service.dart';
import '../widgets/comunes.dart';
import 'incidencia_detalle_screen.dart';
import 'incidencia_form_screen.dart';

class IncidenciasScreen extends StatefulWidget {
  const IncidenciasScreen({super.key});

  @override
  State<IncidenciasScreen> createState() => _IncidenciasScreenState();
}

class _IncidenciasScreenState extends State<IncidenciasScreen> {
  String? _estado;
  late Future<List<Incidencia>> _futuro = IncidenciaService.instance.listar();

  void _recargar() =>
      setState(() => _futuro = IncidenciaService.instance.listar(estado: _estado));

  Future<void> _abrir(Widget pantalla) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => pantalla));
    if (mounted) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barra('Novedades e incidencias', acciones: [
        IconButton(tooltip: 'Recargar', onPressed: _recargar, icon: const Icon(Icons.refresh)),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const IncidenciaFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                for (final e in {null: 'Todas', ...Incidencia.estados}.entries)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(e.value),
                      selected: _estado == e.key,
                      onSelected: (_) {
                        _estado = e.key;
                        _recargar();
                      },
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Carga(
              futuro: _futuro,
              alReintentar: _recargar,
              contenido: (registros) => registros.isEmpty
                  ? const Aviso(
                      icono: Icons.event_note_outlined,
                      texto: 'No hay registros para mostrar.',
                    )
                  : ListaAngosta(
                      children: [
                        for (final r in registros)
                          Tarjeta(
                            child: ListTile(
                              leading: Icon(
                                r.esIncidencia
                                    ? Icons.warning_amber_rounded
                                    : Icons.event_note_outlined,
                                color: r.esIncidencia ? const Color(0xFFB3261E) : colorPrincipal,
                              ),
                              title: Text(r.descripcion,
                                  maxLines: 2, overflow: TextOverflow.ellipsis),
                              subtitle: Text([
                                '${r.nombreClase} · ${r.nombreCategoria} · ${r.nombreEstado}',
                                if (r.referencia.isNotEmpty) r.referencia,
                                '${r.ocurridaEn} · ${r.autor}',
                              ].join('\n')),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => _abrir(IncidenciaDetalleScreen(id: r.id)),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
