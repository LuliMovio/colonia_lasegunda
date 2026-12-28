import 'package:flutter/material.dart';

import '../models/a_cargo.dart';
import '../models/incidencia.dart';
import '../services/a_cargo_service.dart';
import '../services/auth_service.dart';
import '../services/incidencia_service.dart';
import '../widgets/comunes.dart';

/// Alta de una novedad o incidencia. Puede venir ya asociada a un colono o recorrido.
class IncidenciaFormScreen extends StatefulWidget {
  final ColonoResumen? colono;
  final RecorridoACargo? recorrido;

  const IncidenciaFormScreen({super.key, this.colono, this.recorrido});

  @override
  State<IncidenciaFormScreen> createState() => _IncidenciaFormScreenState();
}

class _IncidenciaFormScreenState extends State<IncidenciaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descripcion = TextEditingController();
  final _comunicadoA = TextEditingController();
  late final bool _pideGrupo =
      AuthService.instance.usuarioActual?.rol == 'profesor' && widget.colono == null;
  late Future<List<GrupoACargo>> _grupos = _cargarGrupos();

  String _clase = 'novedad';
  late String? _categoria = widget.recorrido != null ? 'transporte' : null;
  int? _idGrupo;
  DateTime _ocurrida = DateTime.now();
  bool _guardando = false;
  String? _error;

  Future<List<GrupoACargo>> _cargarGrupos() async {
    if (!_pideGrupo) return [];
    final grupos = await ACargoService.instance.grupos();
    if (grupos.length == 1) _idGrupo = grupos.first.id;
    return grupos;
  }

  @override
  void dispose() {
    _descripcion.dispose();
    _comunicadoA.dispose();
    super.dispose();
  }

  static String _dos(int n) => n.toString().padLeft(2, '0');

  String get _ocurridaTexto =>
      '${_ocurrida.year}-${_dos(_ocurrida.month)}-${_dos(_ocurrida.day)} '
      '${_dos(_ocurrida.hour)}:${_dos(_ocurrida.minute)}';

  Future<void> _elegirMomento() async {
    final ahora = DateTime.now();
    final dia = await showDatePicker(
      context: context,
      initialDate: _ocurrida,
      firstDate: ahora.subtract(const Duration(days: 365)),
      lastDate: ahora,
    );
    if (dia == null || !mounted) return;
    final hora = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_ocurrida),
    );
    if (hora == null || !mounted) return;
    setState(() => _ocurrida = DateTime(dia.year, dia.month, dia.day, hora.hour, hora.minute));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await IncidenciaService.instance.crear({
        'clase': _clase,
        'categoria': _categoria,
        'descripcion': _descripcion.text.trim(),
        'comunicadoA': _comunicadoA.text.trim(),
        'ocurridaEn': _ocurridaTexto,
        'dniColono': widget.colono?.dni,
        'idGrupo': _idGrupo,
        'idRecorrido': widget.recorrido?.idRecorrido,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registro guardado.')));
      Navigator.of(context).pop(true);
    } catch (e) {
      // Lo escrito queda en pantalla para poder reintentar.
      if (mounted) setState(() => _error = mensajeDeError(e));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asociado = widget.colono?.nombreCompleto ?? widget.recorrido?.titulo;
    return Scaffold(
      appBar: barra('Registrar novedad'),
      body: Carga(
        futuro: _grupos,
        alReintentar: () => setState(() => _grupos = _cargarGrupos()),
        contenido: (grupos) => _pideGrupo && grupos.isEmpty
            ? const Aviso(
                icono: Icons.groups_outlined,
                texto: 'Para registrar novedades necesitás tener un grupo asignado.',
              )
            : Form(
                key: _formKey,
                child: ListaAngosta(
                  children: [
                    if (asociado != null)
                      Tarjeta(
                        child: ListTile(
                          leading: const Icon(Icons.link, color: colorPrincipal),
                          title: Text(asociado),
                        ),
                      ),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(value: 'novedad', label: Text('Novedad')),
                        ButtonSegment(value: 'incidencia', label: Text('Incidencia')),
                      ],
                      selected: {_clase},
                      onSelectionChanged: (v) => setState(() => _clase = v.first),
                    ),
                    const SizedBox(height: 16),
                    if (grupos.length > 1) ...[
                      DropdownButtonFormField<int>(
                        initialValue: _idGrupo,
                        decoration: const InputDecoration(
                            labelText: 'Grupo', border: OutlineInputBorder()),
                        items: [
                          for (final g in grupos)
                            DropdownMenuItem(value: g.id, child: Text('${g.nombre} · ${g.temporada}')),
                        ],
                        onChanged: (v) => _idGrupo = v,
                        validator: (v) => v == null ? 'Elegí el grupo.' : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    DropdownButtonFormField<String>(
                      initialValue: _categoria,
                      decoration: const InputDecoration(
                          labelText: 'Categoría', border: OutlineInputBorder()),
                      items: [
                        for (final c in Incidencia.categorias.entries)
                          DropdownMenuItem(value: c.key, child: Text(c.value)),
                      ],
                      onChanged: (v) => _categoria = v,
                      validator: (v) => v == null ? 'Elegí una categoría.' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _descripcion,
                      minLines: 4,
                      maxLines: 10,
                      maxLength: 5000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                          labelText: 'Qué pasó',
                          alignLabelWithHint: true,
                          border: OutlineInputBorder()),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Contá qué pasó.' : null,
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: _elegirMomento,
                      icon: const Icon(Icons.schedule),
                      label: Text('Ocurrió: $_ocurridaTexto'),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _comunicadoA,
                      maxLength: 255,
                      decoration: const InputDecoration(
                          labelText: 'A quién se le avisó (opcional)',
                          helperText: 'Es solo constancia: el sistema no envía avisos.',
                          border: OutlineInputBorder()),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(_error!, style: const TextStyle(color: Color(0xFFB3261E))),
                      ),
                    const SizedBox(height: 8),
                    FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: _guardando ? null : _guardar,
                      child: Text(_guardando ? 'Guardando…' : 'Guardar'),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
