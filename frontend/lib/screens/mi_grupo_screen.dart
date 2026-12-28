import 'package:flutter/material.dart';

import '../models/a_cargo.dart';
import '../services/a_cargo_service.dart';
import '../widgets/comunes.dart';
import 'ficha_colono_screen.dart';

class MiGrupoScreen extends StatefulWidget {
  const MiGrupoScreen({super.key});

  @override
  State<MiGrupoScreen> createState() => _MiGrupoScreenState();
}

class _MiGrupoScreenState extends State<MiGrupoScreen> {
  late Future<List<(GrupoACargo, List<ColonoResumen>)>> _futuro = _cargar();

  Future<List<(GrupoACargo, List<ColonoResumen>)>> _cargar() async {
    final servicio = ACargoService.instance;
    final grupos = await servicio.grupos();
    final colonos = await Future.wait(grupos.map((g) => servicio.colonos(g.id)));
    return [for (var i = 0; i < grupos.length; i++) (grupos[i], colonos[i])];
  }

  void _recargar() => setState(() => _futuro = _cargar());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barra('Mi grupo', acciones: [
        IconButton(tooltip: 'Recargar', onPressed: _recargar, icon: const Icon(Icons.refresh)),
      ]),
      body: Carga(
        futuro: _futuro,
        alReintentar: _recargar,
        contenido: (grupos) {
          if (grupos.isEmpty) {
            return const Aviso(
              icono: Icons.groups_outlined,
              texto: 'Todavía no tenés un grupo asignado. Lo asigna administración desde Temporada.',
            );
          }
          return ListaAngosta(
            children: [
              for (final (grupo, colonos) in grupos) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
                  child: Text(
                    '${grupo.nombre} · ${colonos.length} ${colonos.length == 1 ? 'colono' : 'colonos'}\n${grupo.temporada}',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: colorTexto),
                  ),
                ),
                if (colonos.isEmpty)
                  const Tarjeta(child: ListTile(title: Text('El grupo no tiene colonos asignados.'))),
                for (final colono in colonos)
                  Tarjeta(
                    child: ListTile(
                      title: Text(colono.nombreCompleto,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        '${colono.edad} años${colono.tieneDatosInteres ? ' · Tiene indicaciones en la ficha' : ''}',
                      ),
                      leading: Icon(
                        colono.tieneDatosInteres
                            ? Icons.medical_information_outlined
                            : Icons.person_outline,
                        color: colono.tieneDatosInteres ? const Color(0xFFB3261E) : colorPrincipal,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => FichaColonoScreen(colono: colono)),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
