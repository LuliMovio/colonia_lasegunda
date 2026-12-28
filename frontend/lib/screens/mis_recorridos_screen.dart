import 'package:flutter/material.dart';

import '../models/a_cargo.dart';
import '../services/a_cargo_service.dart';
import '../widgets/comunes.dart';
import 'incidencia_form_screen.dart';

class MisRecorridosScreen extends StatefulWidget {
  const MisRecorridosScreen({super.key});

  @override
  State<MisRecorridosScreen> createState() => _MisRecorridosScreenState();
}

class _MisRecorridosScreenState extends State<MisRecorridosScreen> {
  late Future<List<RecorridoACargo>> _futuro = ACargoService.instance.recorridos();

  void _recargar() => setState(() => _futuro = ACargoService.instance.recorridos());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barra('Mis recorridos', acciones: [
        IconButton(tooltip: 'Recargar', onPressed: _recargar, icon: const Icon(Icons.refresh)),
      ]),
      body: Carga(
        futuro: _futuro,
        alReintentar: _recargar,
        contenido: (recorridos) => recorridos.isEmpty
            ? const Aviso(
                icono: Icons.directions_bus_outlined,
                texto: 'No tenés recorridos asignados de hoy en adelante.',
              )
            : ListaAngosta(
                children: [
                  for (final recorrido in recorridos)
                    Tarjeta(
                      child: ListTile(
                        leading: const Icon(Icons.directions_bus_outlined, color: colorPrincipal),
                        title: Text('${recorrido.titulo} · ${recorrido.fecha}',
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text([recorrido.zona, recorrido.descripcion]
                            .where((t) => t.isNotEmpty)
                            .join(' · ')),
                        trailing: IconButton(
                          tooltip: 'Registrar novedad',
                          icon: const Icon(Icons.edit_note),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => IncidenciaFormScreen(recorrido: recorrido),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
