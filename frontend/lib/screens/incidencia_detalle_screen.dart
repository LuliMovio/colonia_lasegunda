import 'package:flutter/material.dart';

import '../models/incidencia.dart';
import '../services/auth_service.dart';
import '../services/incidencia_service.dart';
import '../widgets/comunes.dart';

class IncidenciaDetalleScreen extends StatefulWidget {
  final int id;

  const IncidenciaDetalleScreen({super.key, required this.id});

  @override
  State<IncidenciaDetalleScreen> createState() => _IncidenciaDetalleScreenState();
}

class _IncidenciaDetalleScreenState extends State<IncidenciaDetalleScreen> {
  final _texto = TextEditingController();
  late Future<Incidencia> _futuro = IncidenciaService.instance.obtener(widget.id);
  String? _estado;
  String? _error;
  bool _guardando = false;

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _recargar() =>
      setState(() => _futuro = IncidenciaService.instance.obtener(widget.id));

  Future<void> _guardar() async {
    if (_texto.text.trim().isEmpty) {
      setState(() => _error = 'Escribí el seguimiento.');
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await IncidenciaService.instance
          .agregarSeguimiento(widget.id, _texto.text.trim(), estado: _estado);
      if (!mounted) return;
      _texto.clear();
      _estado = null;
      _recargar();
    } catch (e) {
      if (mounted) setState(() => _error = mensajeDeError(e));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esAdmin = AuthService.instance.usuarioActual?.rol == 'admin';
    return Scaffold(
      appBar: barra('Detalle'),
      body: Carga(
        futuro: _futuro,
        alReintentar: _recargar,
        contenido: (r) => ListaAngosta(
          children: [
            Tarjeta(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${r.nombreClase} · ${r.nombreCategoria} · ${r.nombreEstado}',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: colorTexto)),
                    if (r.referencia.isNotEmpty) Text(r.referencia),
                    const SizedBox(height: 12),
                    SelectableText(r.descripcion, style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 12),
                    Text('Ocurrió: ${r.ocurridaEn}\nRegistró: ${r.autor}'
                        '${r.comunicadoA.isEmpty ? '' : '\nSe avisó a: ${r.comunicadoA}'}'),
                  ],
                ),
              ),
            ),
            for (final s in r.seguimiento)
              Tarjeta(
                child: ListTile(
                  title: Text(s.texto),
                  subtitle: Text([
                    '${s.creadoEn} · ${s.autor}',
                    if (s.estadoNuevo != null)
                      'Pasó a: ${Incidencia.estados[s.estadoNuevo] ?? s.estadoNuevo}',
                  ].join('\n')),
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _texto,
              minLines: 2,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                  labelText: 'Agregar seguimiento',
                  errorText: _error,
                  border: const OutlineInputBorder()),
            ),
            if (esAdmin) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String?>(
                key: ValueKey(r.seguimiento.length),
                initialValue: _estado,
                decoration:
                    const InputDecoration(labelText: 'Estado', border: OutlineInputBorder()),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Sin cambios')),
                  for (final e in Incidencia.estados.entries)
                    if (e.key != r.estado) DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (v) => _estado = v,
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              onPressed: _guardando ? null : _guardar,
              child: Text(_guardando ? 'Guardando…' : 'Guardar seguimiento'),
            ),
          ],
        ),
      ),
    );
  }
}
