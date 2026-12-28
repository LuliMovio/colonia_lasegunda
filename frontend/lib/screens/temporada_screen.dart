// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/temporada.dart';
import '../services/api_client.dart';
import '../services/temporada_service.dart';
import '../utils/descarga_stub.dart'
    if (dart.library.html) '../utils/descarga_web.dart';
import '../utils/file_picker_stub.dart'
    if (dart.library.html) '../utils/file_picker_web.dart' as picker;

class TemporadaScreen extends StatefulWidget {
  const TemporadaScreen({super.key});

  @override
  State<TemporadaScreen> createState() => _TemporadaScreenState();
}

class _TemporadaScreenState extends State<TemporadaScreen> {
  final _service = TemporadaService.instance;
  final _formCrear = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _inicioCtrl = TextEditingController(
    text: DateTime.now().toIso8601String().substring(0, 10),
  );
  final _finCtrl = TextEditingController(
    text: DateTime.now().add(const Duration(days: 45)).toIso8601String().substring(0, 10),
  );

  List<TemporadaItem> _items = [];
  TemporadaDetalle? _detalle;
  int? _seleccionada;
  bool _cargando = true;
  bool _accionando = false;
  String? _error;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _inicioCtrl.dispose();
    _finCtrl.dispose();
    super.dispose();
  }

  void _ponerMensaje(String mensaje) {
    if (!mounted) return;
    setState(() {
      _aviso = mensaje;
      _error = null;
    });
  }

  void _ponerError(Object error) {
    if (!mounted) return;
    setState(() {
      _error = error.toString().replaceFirst('Exception: ', '');
      _aviso = null;
    });
  }

  Future<void> _cargar({int? id}) async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final items = await _service.listar();
      final objetivo = id ?? _seleccionada;

      if (items.isEmpty) {
        _items = [];
        _detalle = null;
        _seleccionada = null;
      } else {
        _items = items;
        final elegido = items.any((item) => item.id == objetivo)
            ? objetivo!
            : items.first.id;
        _seleccionada = elegido;
        _detalle = await _service.obtener(elegido);
      }
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }


  Future<void> _elegirFecha(TextEditingController controlador) async {
    final inicial = DateTime.tryParse(controlador.text) ?? DateTime.now();
    final elegida = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (elegida != null && mounted) {
      setState(() => controlador.text = elegida.toIso8601String().substring(0, 10));
    }
  }

  Widget _campoFecha(String etiqueta, TextEditingController controlador) {
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: 'AAAA-MM-DD',
        suffixIcon: IconButton(
          tooltip: 'Elegir fecha',
          icon: const Icon(Icons.calendar_today_outlined),
          onPressed: () => _elegirFecha(controlador),
        ),
      ),
      validator: (valor) {
        if (valor == null || valor.trim().isEmpty) return 'La fecha es obligatoria.';
        if (DateTime.tryParse(valor.trim()) == null) return 'Use el formato AAAA-MM-DD.';
        return null;
      },
    );
  }

  Future<void> _crear() async {
    if (!_formCrear.currentState!.validate()) return;

    setState(() => _accionando = true);
    try {
      final creada = await _service.crear(
        nombre: _nombreCtrl.text.trim(),
        fechaInicio: _inicioCtrl.text.trim(),
        fechaFin: _finCtrl.text.trim(),
      );
      _nombreCtrl.clear();
      await _cargar(id: creada.id);
      _ponerMensaje('Temporada creada con los 5 grupos etarios.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _asignarColonos() async {
    final detalle = _detalle;
    if (detalle == null) return;

    setState(() => _accionando = true);
    try {
      final resultado = await _service.asignarColonos(detalle.id);
      if (!mounted) return;
      setState(() => _detalle = resultado.temporada);
      _ponerMensaje(
        '${resultado.asignados} colonos asignados por edad.'
        '${resultado.sinGrupo > 0 ? ' ${resultado.sinGrupo} quedaron fuera de los rangos.' : ''}',
      );
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _editarTemporada() async {
    final detalle = _detalle;
    if (detalle == null) return;

    final nombre = TextEditingController(text: detalle.nombre);
    final inicio = TextEditingController(text: detalle.fechaInicio);
    final fin = TextEditingController(text: detalle.fechaFin);

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Editar temporada'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombre,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 12),
            TextField(controller: inicio, decoration: const InputDecoration(labelText: 'Fecha de inicio')),
            const SizedBox(height: 12),
            TextField(controller: fin, decoration: const InputDecoration(labelText: 'Fecha de fin')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    );

    if (guardar != true) {
      nombre.dispose();
      inicio.dispose();
      fin.dispose();
      return;
    }

    setState(() => _accionando = true);
    try {
      final editada = await _service.actualizar(
        id: detalle.id,
        nombre: nombre.text.trim(),
        fechaInicio: inicio.text.trim(),
        fechaFin: fin.text.trim(),
      );
      if (!mounted) return;
      setState(() => _detalle = editada);
      _ponerMensaje('Temporada actualizada.');
    } catch (e) {
      _ponerError(e);
    } finally {
      nombre.dispose();
      inicio.dispose();
      fin.dispose();
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _editarGrupo(GrupoEtario grupo) async {
    final detalle = _detalle;
    if (detalle == null) return;

    final nombre = TextEditingController(text: grupo.nombre);
    final minima = TextEditingController(text: grupo.edadMinima?.toString() ?? '');
    final maxima = TextEditingController(text: grupo.edadMaxima?.toString() ?? '');

    final guardar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Editar ${grupo.nombre}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nombre, decoration: const InputDecoration(labelText: 'Nombre del grupo')),
            const SizedBox(height: 12),
            TextField(controller: minima, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Edad mínima')),
            const SizedBox(height: 12),
            TextField(controller: maxima, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Edad máxima')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
        ],
      ),
    );

    if (guardar != true) {
      nombre.dispose();
      minima.dispose();
      maxima.dispose();
      return;
    }

    final min = int.tryParse(minima.text.trim());
    final max = int.tryParse(maxima.text.trim());
    if (nombre.text.trim().isEmpty || min == null || max == null || min > max) {
      nombre.dispose();
      minima.dispose();
      maxima.dispose();
      _ponerError('Revisá el nombre y el rango etario.');
      return;
    }

    setState(() => _accionando = true);
    try {
      final editada = await _service.actualizarGrupo(
        idTemporada: detalle.id,
        idGrupo: grupo.id,
        nombre: nombre.text.trim(),
        edadMinima: min,
        edadMaxima: max,
      );
      if (!mounted) return;
      setState(() => _detalle = editada);
      _ponerMensaje('Grupo etario actualizado.');
    } catch (e) {
      _ponerError(e);
    } finally {
      nombre.dispose();
      minima.dispose();
      maxima.dispose();
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _eliminar() async {
    final detalle = _detalle;
    if (detalle == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar temporada'),
        content: Text('¿Eliminar "${detalle.nombre}" y sus grupos? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFB3261E)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _accionando = true);
    try {
      await _service.eliminar(detalle.id);
      if (!mounted) return;
      setState(() {
        _seleccionada = null;
        _detalle = null;
      });
      await _cargar();
      _ponerMensaje('Temporada eliminada.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _asignarColonoManual(GrupoEtario grupo) async {
    final detalle = _detalle;
    if (detalle == null) return;

    final disponibles = detalle.colonosDisponibles;
    if (disponibles.isEmpty) {
      _ponerError('No hay colonos cargados en el sistema.');
      return;
    }

    String? dni = disponibles.first.dni;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Agregar colono a ${grupo.nombre}'),
          content: DropdownButtonFormField<String>(
            value: dni,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Colono'),
            items: disponibles
                .map((c) => DropdownMenuItem<String>(
                      value: c.dni,
                      child: Text('${c.nombreCompleto} (${c.edad} años)'),
                    ))
                .toList(),
            onChanged: (v) => setLocal(() => dni = v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Asignar')),
          ],
        ),
      ),
    );
    if (ok != true || dni == null) return;

    setState(() => _accionando = true);
    try {
      final actualizado = await _service.asignarColonoManual(idTemporada: detalle.id, idGrupo: grupo.id, dni: dni!);
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Colono asignado al grupo.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _quitarColono(GrupoEtario grupo, ColonoAsignado colono) async {
    final detalle = _detalle;
    if (detalle == null) return;
    setState(() => _accionando = true);
    try {
      final actualizado = await _service.quitarColono(idTemporada: detalle.id, idGrupo: grupo.id, dni: colono.dni);
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Colono quitado del grupo.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _asignarDocente(GrupoEtario grupo) async {
    final detalle = _detalle;
    if (detalle == null) return;
    if (detalle.profesores.isEmpty) {
      _ponerError('No hay profesores cargados. Creá un profesor desde "Gestión de usuarios".');
      return;
    }

    int? idPersonal = detalle.profesores.first.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Asignar profesor a ${grupo.nombre}'),
          content: DropdownButtonFormField<int>(
            value: idPersonal,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Profesor'),
            items: detalle.profesores
                .map((p) => DropdownMenuItem<int>(value: p.id, child: Text(p.nombreCompleto)))
                .toList(),
            onChanged: (v) => setLocal(() => idPersonal = v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Asignar')),
          ],
        ),
      ),
    );
    if (ok != true || idPersonal == null) return;

    setState(() => _accionando = true);
    try {
      final actualizado = await _service.asignarDocente(idTemporada: detalle.id, idGrupo: grupo.id, idPersonal: idPersonal!);
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Profesor asignado al grupo.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _quitarDocente(GrupoEtario grupo, DocenteAsignado docente) async {
    final detalle = _detalle;
    if (detalle == null) return;
    setState(() => _accionando = true);
    try {
      final actualizado = await _service.quitarDocente(
        idTemporada: detalle.id,
        idGrupo: grupo.id,
        idAsignacion: docente.asignacionId,
      );
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Profesor quitado del grupo.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _asignarCoordinador() async {
    final detalle = _detalle;
    if (detalle == null) return;
    if (detalle.coordinadoresDisponibles.isEmpty) {
      _ponerError('No hay coordinadores cargados. Creá uno desde "Gestión de usuarios".');
      return;
    }

    int? idPersonal = detalle.coordinadoresDisponibles.first.id;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Asignar coordinador a la temporada'),
          content: DropdownButtonFormField<int>(
            value: idPersonal,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Coordinador'),
            items: detalle.coordinadoresDisponibles
                .map((p) => DropdownMenuItem<int>(value: p.id, child: Text(p.nombreCompleto)))
                .toList(),
            onChanged: (v) => setLocal(() => idPersonal = v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Asignar')),
          ],
        ),
      ),
    );
    if (ok != true || idPersonal == null) return;

    setState(() => _accionando = true);
    try {
      final actualizado = await _service.asignarCoordinador(idTemporada: detalle.id, idPersonal: idPersonal!);
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Coordinador asignado a la temporada.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _quitarCoordinador(DocenteAsignado coord) async {
    final detalle = _detalle;
    if (detalle == null) return;
    setState(() => _accionando = true);
    try {
      final actualizado = await _service.quitarCoordinador(
        idTemporada: detalle.id,
        idAsignacion: coord.asignacionId,
      );
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Coordinador quitado de la temporada.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _agregarActividad(GrupoEtario grupo) async {
    final detalle = _detalle;
    if (detalle == null) return;
    if (detalle.profesores.isEmpty) {
      _ponerError('No hay profesores cargados para registrar la actividad.');
      return;
    }

    final descripcion = TextEditingController();
    final observaciones = TextEditingController();
    final fecha = TextEditingController(text: detalle.fechaInicio);
    int? idPersonal = detalle.profesores.first.id;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Nueva actividad · ${grupo.nombre}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: fecha, decoration: const InputDecoration(labelText: 'Fecha (AAAA-MM-DD)')),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  value: idPersonal,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Profesor'),
                  items: detalle.profesores
                      .map((p) => DropdownMenuItem<int>(value: p.id, child: Text(p.nombreCompleto)))
                      .toList(),
                  onChanged: (v) => setLocal(() => idPersonal = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descripcion,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Descripción / planificación'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: observaciones,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Observaciones (opcional)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Guardar')),
          ],
        ),
      ),
    );

    if (ok != true || idPersonal == null) {
      descripcion.dispose();
      observaciones.dispose();
      fecha.dispose();
      return;
    }

    setState(() => _accionando = true);
    try {
      final actualizado = await _service.crearActividad(
        idTemporada: detalle.id,
        idGrupo: grupo.id,
        idPersonal: idPersonal!,
        fecha: fecha.text.trim(),
        descripcion: descripcion.text.trim(),
        observaciones: observaciones.text.trim(),
      );
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Actividad agregada.');
    } catch (e) {
      _ponerError(e);
    } finally {
      descripcion.dispose();
      observaciones.dispose();
      fecha.dispose();
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _eliminarActividad(GrupoEtario grupo, ActividadGrupo actividad) async {
    final detalle = _detalle;
    if (detalle == null) return;
    setState(() => _accionando = true);
    try {
      final actualizado = await _service.eliminarActividad(
        idTemporada: detalle.id,
        idGrupo: grupo.id,
        idActividad: actividad.id,
      );
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Actividad eliminada.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  String _urlMedia(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) return url;
    final base = ApiConfig.baseUrl.replaceFirst(RegExp(r'/api/?$'), '');
    return '$base$url';
  }

  // Los archivos piden sesión, así que no alcanza con abrir la dirección.
  Future<void> _descargarMedia(String url) async {
    try {
      descargar(await ApiClient.instance.bajarArchivo(url), url.split('/').last);
    } catch (e) {
      _ponerError(e);
    }
  }

  Future<void> _agregarMedia(GrupoEtario grupo) async {
    final detalle = _detalle;
    if (detalle == null) return;

    try {
      final archivo = await picker.pickImageOrVideo();
      if (archivo == null || !mounted) return;

      final tituloCtrl = TextEditingController(text: archivo.name);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Subir ${archivo.mimeType.startsWith('video/') ? 'video' : 'foto'} · ${grupo.nombre}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Archivo: ${archivo.name}', style: const TextStyle(fontSize: 13)),
              const SizedBox(height: 12),
              TextField(
                controller: tituloCtrl,
                decoration: const InputDecoration(labelText: 'Título (opcional)'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Subir')),
          ],
        ),
      );

      if (ok != true) {
        tituloCtrl.dispose();
        return;
      }

      final tipo = archivo.mimeType.startsWith('video/') ? 'video' : 'foto';
      final titulo = tituloCtrl.text.trim();
      tituloCtrl.dispose();

      setState(() => _accionando = true);
      final actualizado = await _service.crearMedia(
        idTemporada: detalle.id,
        idGrupo: grupo.id,
        tipo: tipo,
        bytes: archivo.bytes,
        filename: archivo.name,
        titulo: titulo,
      );
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Archivo subido correctamente.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Future<void> _eliminarMedia(GrupoEtario grupo, MediaGrupo media) async {
    final detalle = _detalle;
    if (detalle == null) return;
    setState(() => _accionando = true);
    try {
      final actualizado = await _service.eliminarMedia(
        idTemporada: detalle.id,
        idGrupo: grupo.id,
        idMedia: media.id,
      );
      if (!mounted) return;
      setState(() => _detalle = actualizado);
      _ponerMensaje('Foto/video eliminado.');
    } catch (e) {
      _ponerError(e);
    } finally {
      if (mounted) setState(() => _accionando = false);
    }
  }

  Widget _encabezadoSeccion(String titulo, {String? subtitulo}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1F3D33),
              ),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 4),
          Text(subtitulo, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ],
    );
  }

  Widget _chip(String texto, IconData icono) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2E7D5B).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 16, color: const Color(0xFF2E7D5B)),
          const SizedBox(width: 6),
          Text(texto, style: const TextStyle(fontSize: 12, color: Color(0xFF1F3D33))),
        ],
      ),
    );
  }

  Widget _subtituloBloque(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Text(
        texto,
        style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1F3D33)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detalle = _detalle;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D5B),
        foregroundColor: Colors.white,
        title: const Text('Temporada'),
        actions: [
          IconButton(tooltip: 'Actualizar', onPressed: () => _cargar(), icon: const Icon(Icons.refresh)),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_aviso != null)
                Card(
                  elevation: 0,
                  color: const Color(0xFFE8F5EE),
                  child: ListTile(
                    leading: const Icon(Icons.check_circle_outline, color: Color(0xFF2E7D5B)),
                    title: Text(_aviso!),
                    trailing: IconButton(icon: const Icon(Icons.close, size: 18), onPressed: () => setState(() => _aviso = null)),
                  ),
                ),
              if (_error != null)
                Card(
                  elevation: 0,
                  color: const Color(0xFFFDECEA),
                  child: ListTile(
                    leading: const Icon(Icons.error_outline, color: Color(0xFFB3261E)),
                    title: Text(_error!),
                    trailing: TextButton(onPressed: () => _cargar(), child: const Text('Reintentar')),
                  ),
                ),
              if (_cargando)
                const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
              else ...[
                Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE3E8E5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formCrear,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _encabezadoSeccion('Nueva temporada', subtitulo: 'Se crean automáticamente los 5 grupos etarios.'),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nombreCtrl,
                            decoration: const InputDecoration(labelText: 'Nombre'),
                            validator: (valor) => valor == null || valor.trim().isEmpty ? 'El nombre es obligatorio.' : null,
                          ),
                          const SizedBox(height: 12),
                          _campoFecha('Fecha de inicio', _inicioCtrl),
                          const SizedBox(height: 12),
                          _campoFecha('Fecha de fin', _finCtrl),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _accionando ? null : _crear,
                            icon: const Icon(Icons.add),
                            label: Text(_accionando ? 'Guardando...' : 'Crear temporada'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_items.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE3E8E5))),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: DropdownButtonFormField<int>(
                        initialValue: _seleccionada,
                        decoration: const InputDecoration(labelText: 'Temporada activa'),
                        items: _items
                            .map((item) => DropdownMenuItem<int>(value: item.id, child: Text('${item.nombre} · ${item.fechaInicio}')))
                            .toList(),
                        onChanged: (id) {
                          if (id != null) _cargar(id: id);
                        },
                      ),
                    ),
                  ),
                ],
                if (detalle != null) ...[
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE3E8E5))),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(detalle.nombre, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: const Color(0xFF1F3D33))),
                                    const SizedBox(height: 4),
                                    Text('${detalle.fechaInicio} a ${detalle.fechaFin}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                                  ],
                                ),
                              ),
                              IconButton(tooltip: 'Editar temporada', onPressed: _accionando ? null : _editarTemporada, icon: const Icon(Icons.edit_outlined)),
                              IconButton(tooltip: 'Eliminar temporada', onPressed: _accionando ? null : _eliminar, icon: const Icon(Icons.delete_outline, color: Color(0xFFB3261E))),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _chip('${detalle.grupos.length} grupos', Icons.groups_outlined),
                              _chip('${detalle.totalColonos} colonos', Icons.person_outline),
                              _chip('${detalle.totalDocentes} profes', Icons.school_outlined),
                              _chip('${detalle.totalCoordinadores} coordinadores', Icons.manage_accounts_outlined),
                              _chip('${detalle.recorridos.length} recorridos', Icons.directions_bus_outlined),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _accionando ? null : _asignarColonos,
                              icon: const Icon(Icons.auto_awesome_outlined),
                              label: Text(_accionando ? 'Procesando...' : 'Asignar colonos por edad'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Los perfiles no se borran al terminar la temporada. Podés volver a asignarlos manualmente en la siguiente.',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE3E8E5))),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _encabezadoSeccion('Grupos etarios', subtitulo: 'Cada grupo incluye colonos, profes, planificación y fotos/videos.'),
                          const SizedBox(height: 12),
                          ...detalle.grupos.map((grupo) => ExpansionTile(
                                key: ValueKey('grupo-${grupo.id}-${grupo.colonos.length}-${grupo.docentes.length}-${grupo.actividades.length}-${grupo.media.length}'),
                                tilePadding: EdgeInsets.zero,
                                childrenPadding: const EdgeInsets.only(bottom: 12),
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF2E7D5B).withValues(alpha: 0.12),
                                  child: Text('${grupo.edadMinima ?? '?'}', style: const TextStyle(color: Color(0xFF2E7D5B), fontSize: 12, fontWeight: FontWeight.w700)),
                                ),
                                title: Text(grupo.nombre, style: const TextStyle(fontWeight: FontWeight.w600)),
                                subtitle: Text('${grupo.rango} · ${grupo.colonos.length} colonos · ${grupo.docentes.length} profes', style: const TextStyle(fontSize: 12)),
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: _accionando ? null : () => _editarGrupo(grupo),
                                      icon: const Icon(Icons.edit_outlined, size: 18),
                                      label: const Text('Editar grupo'),
                                    ),
                                  ),
                                  const Divider(),
                                  _subtituloBloque('Profes asignados'),
                                  if (grupo.docentes.isEmpty)
                                    const Text('Sin profes asignados.', style: TextStyle(color: Colors.grey, fontSize: 13))
                                  else
                                    ...grupo.docentes.map((d) => ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: const Icon(Icons.school_outlined, color: Color(0xFF2E7D5B)),
                                          title: Text(d.nombreCompleto),
                                          subtitle: Text('DNI ${d.dni}', style: const TextStyle(fontSize: 12)),
                                          trailing: IconButton(
                                            tooltip: 'Quitar profesor',
                                            onPressed: _accionando ? null : () => _quitarDocente(grupo, d),
                                            icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFB3261E)),
                                          ),
                                        )),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: _accionando ? null : () => _asignarDocente(grupo),
                                      icon: const Icon(Icons.person_add_alt_1_outlined),
                                      label: const Text('Asignar profesor'),
                                    ),
                                  ),
                                  const Divider(),
                                  _subtituloBloque('Colonos del grupo'),
                                  if (grupo.colonos.isEmpty)
                                    const Text('Sin colonos asignados.', style: TextStyle(color: Colors.grey, fontSize: 13))
                                  else
                                    ...grupo.colonos.map((c) => ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: const Icon(Icons.person_outline, color: Color(0xFF2E7D5B)),
                                          title: Text(c.nombreCompleto),
                                          subtitle: Text('DNI ${c.dni} · ${c.edad} años', style: const TextStyle(fontSize: 12)),
                                          trailing: IconButton(
                                            tooltip: 'Quitar colono',
                                            onPressed: _accionando ? null : () => _quitarColono(grupo, c),
                                            icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFB3261E)),
                                          ),
                                        )),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: _accionando ? null : () => _asignarColonoManual(grupo),
                                      icon: const Icon(Icons.person_add_outlined),
                                      label: const Text('Agregar colono manualmente'),
                                    ),
                                  ),
                                  const Divider(),
                                  _subtituloBloque('Planificación de actividades'),
                                  if (grupo.actividades.isEmpty)
                                    const Text('Sin actividades cargadas.', style: TextStyle(color: Colors.grey, fontSize: 13))
                                  else
                                    ...grupo.actividades.map((a) => ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: const Icon(Icons.event_note_outlined, color: Color(0xFF2E7D5B)),
                                          title: Text(a.descripcion),
                                          subtitle: Text(
                                            '${a.fecha}${a.profesor.isNotEmpty ? ' · ${a.profesor}' : ''}${a.observaciones.isNotEmpty ? '\n${a.observaciones}' : ''}',
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          isThreeLine: a.observaciones.isNotEmpty,
                                          trailing: IconButton(
                                            tooltip: 'Eliminar actividad',
                                            onPressed: _accionando ? null : () => _eliminarActividad(grupo, a),
                                            icon: const Icon(Icons.delete_outline, color: Color(0xFFB3261E)),
                                          ),
                                        )),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: _accionando ? null : () => _agregarActividad(grupo),
                                      icon: const Icon(Icons.add_task_outlined),
                                      label: const Text('Agregar actividad'),
                                    ),
                                  ),
                                  const Divider(),
                                  _subtituloBloque('Fotos y videos'),
                                  if (grupo.media.isEmpty)
                                    const Text('Sin fotos ni videos cargados.', style: TextStyle(color: Colors.grey, fontSize: 13))
                                  else
                                    ...grupo.media.map((m) {
                                      final url = _urlMedia(m.url);
                                      final esVideo = m.tipo == 'video';
                                      return Padding(
                                        padding: const EdgeInsets.only(bottom: 10),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(8),
                                              child: esVideo
                                                  ? Container(
                                                      width: 72,
                                                      height: 72,
                                                      color: const Color(0xFFE8F5EE),
                                                      child: const Icon(Icons.videocam_outlined, color: Color(0xFF2E7D5B), size: 32),
                                                    )
                                                  : Image.network(
                                                      url,
                                                      headers: ApiClient.instance.encabezadoSesion,
                                                      width: 72,
                                                      height: 72,
                                                      fit: BoxFit.cover,
                                                      errorBuilder: (_, __, ___) => Container(
                                                        width: 72,
                                                        height: 72,
                                                        color: const Color(0xFFE8F5EE),
                                                        child: const Icon(Icons.broken_image_outlined, color: Color(0xFF2E7D5B)),
                                                      ),
                                                    ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(m.titulo.isNotEmpty ? m.titulo : (esVideo ? 'Video' : 'Foto'),
                                                      style: const TextStyle(fontWeight: FontWeight.w600)),
                                                  const SizedBox(height: 2),
                                                  TextButton.icon(
                                                    onPressed: () => _descargarMedia(url),
                                                    icon: const Icon(Icons.download_outlined, size: 18),
                                                    label: const Text('Descargar'),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(esVideo ? 'Video subido' : 'Foto subida', style: const TextStyle(fontSize: 11, color: Color(0xFF2E7D5B))),
                                                ],
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Eliminar',
                                              onPressed: _accionando ? null : () => _eliminarMedia(grupo, m),
                                              icon: const Icon(Icons.delete_outline, color: Color(0xFFB3261E)),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      onPressed: _accionando ? null : () => _agregarMedia(grupo),
                                      icon: const Icon(Icons.upload_file_outlined),
                                      label: const Text('Subir foto/video'),
                                    ),
                                  ),
                                ],
                              )),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE3E8E5))),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _encabezadoSeccion('Coordinadores de la temporada', subtitulo: 'Asignados a la temporada (separados de los grupos etarios). Trabajan junto a los recorridos.'),
                          const SizedBox(height: 12),
                          if (detalle.coordinadoresAsignados.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8),
                              child: Text('Todavía no hay coordinadores asignados a esta temporada.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            )
                          else
                            ...detalle.coordinadoresAsignados.map((c) => ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    backgroundColor: const Color(0xFF2E7D5B).withValues(alpha: 0.12),
                                    child: const Icon(Icons.manage_accounts_outlined, color: Color(0xFF2E7D5B), size: 20),
                                  ),
                                  title: Text(c.nombreCompleto, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  subtitle: Text('DNI ${c.dni}${(c.desde != null && c.desde!.isNotEmpty) ? ' · Desde ${c.desde}' : ''}', style: const TextStyle(fontSize: 12)),
                                  trailing: IconButton(
                                    tooltip: 'Quitar coordinador',
                                    onPressed: _accionando ? null : () => _quitarCoordinador(c),
                                    icon: const Icon(Icons.remove_circle_outline, color: Color(0xFFB3261E)),
                                  ),
                                )),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: _accionando ? null : _asignarCoordinador,
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: const Text('Asignar coordinador'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 0,
                    color: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE3E8E5))),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _encabezadoSeccion('Recorridos en la temporada', subtitulo: 'Recorridos con fechas dentro del rango de la temporada (separados de los grupos etarios).'),
                          const SizedBox(height: 12),
                          if (detalle.recorridos.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Text('Todavía no hay recorridos planificados en este rango de fechas.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                            )
                          else
                            ...detalle.recorridos.map(
                              (recorrido) => ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFF2E7D5B).withValues(alpha: 0.12),
                                  child: const Icon(Icons.directions_bus_outlined, color: Color(0xFF2E7D5B), size: 20),
                                ),
                                title: Text(
                                  recorrido.zona.isEmpty ? recorrido.etiqueta : '${recorrido.etiqueta} · ${recorrido.zona}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                subtitle: Text('${recorrido.dias} días · ${recorrido.pasajeros} pasajeros · ${recorrido.vehiculos} vehículos · ${recorrido.coordinadores} coordinadores'),
                                trailing: Chip(label: Text(recorrido.estado), visualDensity: VisualDensity.compact),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
