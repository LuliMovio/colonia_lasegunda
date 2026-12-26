import '../models/temporada.dart';
import 'api_client.dart';

class TemporadaService {
  TemporadaService._();
  static final TemporadaService instance = TemporadaService._();

  final ApiClient _api = ApiClient.instance;

  Future<List<TemporadaItem>> listar() async {
    final data = await _api.get('/temporadas') as List<dynamic>;
    return data
        .whereType<Map<String, dynamic>>()
        .map(TemporadaItem.fromJson)
        .toList();
  }

  Future<TemporadaDetalle> obtener(int id) async {
    final data = await _api.get('/temporadas/$id') as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> crear({
    required String nombre,
    required String fechaInicio,
    required String fechaFin,
  }) async {
    final data = await _api.post('/temporadas', {
      'nombre': nombre,
      'fechaInicio': fechaInicio,
      'fechaFin': fechaFin,
    }) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> actualizar({
    required int id,
    required String nombre,
    required String fechaInicio,
    required String fechaFin,
  }) async {
    final data = await _api.put('/temporadas/$id', {
      'nombre': nombre,
      'fechaInicio': fechaInicio,
      'fechaFin': fechaFin,
    }) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<void> eliminar(int id) async {
    await _api.delete('/temporadas/$id');
  }

  Future<TemporadaDetalle> actualizarGrupo({
    required int idTemporada,
    required int idGrupo,
    required String nombre,
    required int edadMinima,
    required int edadMaxima,
  }) async {
    final data = await _api.put(
      '/temporadas/$idTemporada/grupos/$idGrupo',
      {
        'nombre': nombre,
        'edadMinima': edadMinima,
        'edadMaxima': edadMaxima,
      },
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<ResultadoAsignacion> asignarColonos(int id) async {
    final data = await _api.post(
      '/temporadas/$id/asignar-colonos',
      const {},
    ) as Map<String, dynamic>;
    return ResultadoAsignacion.fromJson(data);
  }

  Future<TemporadaDetalle> asignarColonoManual({
    required int idTemporada,
    required int idGrupo,
    required String dni,
  }) async {
    final data = await _api.post(
      '/temporadas/$idTemporada/grupos/$idGrupo/colonos',
      {'dni': dni},
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> quitarColono({
    required int idTemporada,
    required int idGrupo,
    required String dni,
  }) async {
    final data = await _api.delete(
      '/temporadas/$idTemporada/grupos/$idGrupo/colonos/$dni',
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> asignarDocente({
    required int idTemporada,
    required int idGrupo,
    required int idPersonal,
  }) async {
    final data = await _api.post(
      '/temporadas/$idTemporada/grupos/$idGrupo/docentes',
      {'idPersonal': idPersonal},
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> quitarDocente({
    required int idTemporada,
    required int idGrupo,
    required int idAsignacion,
  }) async {
    final data = await _api.delete(
      '/temporadas/$idTemporada/grupos/$idGrupo/docentes/$idAsignacion',
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> crearActividad({
    required int idTemporada,
    required int idGrupo,
    required int idPersonal,
    required String fecha,
    required String descripcion,
    String? observaciones,
  }) async {
    final data = await _api.post(
      '/temporadas/$idTemporada/grupos/$idGrupo/actividades',
      {
        'idPersonal': idPersonal,
        'fecha': fecha,
        'descripcion': descripcion,
        'observaciones': observaciones ?? '',
      },
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> eliminarActividad({
    required int idTemporada,
    required int idGrupo,
    required int idActividad,
  }) async {
    final data = await _api.delete(
      '/temporadas/$idTemporada/grupos/$idGrupo/actividades/$idActividad',
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> crearMedia({
    required int idTemporada,
    required int idGrupo,
    required String tipo,
    required List<int> bytes,
    required String filename,
    String? titulo,
  }) async {
    final data = await _api.postMultipart(
      '/temporadas/$idTemporada/grupos/$idGrupo/media',
      bytes: bytes,
      filename: filename,
      fields: {
        'tipo': tipo,
        'titulo': titulo ?? '',
      },
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> asignarCoordinador({
    required int idTemporada,
    required int idPersonal,
  }) async {
    final data = await _api.post(
      '/temporadas/$idTemporada/coordinadores',
      {'idPersonal': idPersonal},
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> quitarCoordinador({
    required int idTemporada,
    required int idAsignacion,
  }) async {
    final data = await _api.delete(
      '/temporadas/$idTemporada/coordinadores/$idAsignacion',
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }

  Future<TemporadaDetalle> eliminarMedia({
    required int idTemporada,
    required int idGrupo,
    required int idMedia,
  }) async {
    final data = await _api.delete(
      '/temporadas/$idTemporada/grupos/$idGrupo/media/$idMedia',
    ) as Map<String, dynamic>;
    return TemporadaDetalle.fromJson(data);
  }
}
