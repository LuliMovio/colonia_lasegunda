import 'package:flutter/material.dart';

import '../models/registro_auditoria.dart';
import '../services/auditoria_service.dart';
import '../widgets/comunes.dart';

class AuditoriaScreen extends StatefulWidget {
  const AuditoriaScreen({super.key});

  @override
  State<AuditoriaScreen> createState() => _AuditoriaScreenState();
}

class _AuditoriaScreenState extends State<AuditoriaScreen> {
  static const _acciones = {
    'crear': 'creó',
    'modificar': 'modificó',
    'eliminar': 'eliminó',
    'consultar': 'consultó',
  };

  int? _antesDe;
  late Future<List<RegistroAuditoria>> _futuro = AuditoriaService.instance.listar();

  void _cargar(int? antesDe) => setState(() {
        _antesDe = antesDe;
        _futuro = AuditoriaService.instance.listar(antesDe: antesDe);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barra('Auditoría', acciones: [
        IconButton(
            tooltip: 'Ver lo último',
            onPressed: () => _cargar(null),
            icon: const Icon(Icons.refresh)),
      ]),
      body: Carga(
        futuro: _futuro,
        alReintentar: () => _cargar(_antesDe),
        contenido: (registros) => registros.isEmpty
            ? const Aviso(icono: Icons.history, texto: 'No hay más movimientos registrados.')
            : ListaAngosta(
                children: [
                  for (final r in registros)
                    Tarjeta(
                      child: ListTile(
                        title: Text('${r.usuario} ${_acciones[r.accion] ?? r.accion} ${r.recurso}'),
                        subtitle: Text('${r.fechaHora} · ${r.rol}'),
                      ),
                    ),
                  if (registros.length == 100)
                    TextButton(
                      onPressed: () => _cargar(registros.last.id),
                      child: const Text('Ver anteriores'),
                    ),
                ],
              ),
      ),
    );
  }
}
