import '../models/incidencia.dart';
import 'api_client.dart';

class IncidenciaService {
  IncidenciaService._();
  static final IncidenciaService instance = IncidenciaService._();

  final ApiClient _api = ApiClient.instance;

  Future<List<Incidencia>> listar({String? estado}) async {
    final filtro = estado == null ? '' : '?estado=$estado';
    final data = await _api.get('/incidencias$filtro') as List<dynamic>;
    return data.map((e) => Incidencia.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Incidencia> obtener(int id) async =>
      Incidencia.fromJson(await _api.get('/incidencias/$id') as Map<String, dynamic>);

  Future<void> crear(Map<String, dynamic> datos) => _api.post('/incidencias', datos);

  Future<void> agregarSeguimiento(int id, String texto, {String? estado}) => _api.post(
        '/incidencias/$id/seguimiento',
        {'texto': texto, if (estado != null) 'estado': estado},
      );
}
