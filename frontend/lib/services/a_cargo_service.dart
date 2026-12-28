import '../models/a_cargo.dart';
import 'api_client.dart';

class ACargoService {
  ACargoService._();
  static final ACargoService instance = ACargoService._();

  final ApiClient _api = ApiClient.instance;

  Future<List<T>> _lista<T>(String path, T Function(Map<String, dynamic>) leer) async {
    final data = await _api.get(path) as List<dynamic>;
    return data.map((e) => leer(e as Map<String, dynamic>)).toList();
  }

  Future<List<GrupoACargo>> grupos() => _lista('/mi/grupos', GrupoACargo.fromJson);

  Future<List<ColonoResumen>> colonos(int idGrupo) =>
      _lista('/mi/grupos/$idGrupo/colonos', ColonoResumen.fromJson);

  Future<List<RecorridoACargo>> recorridos() => _lista('/mi/recorridos', RecorridoACargo.fromJson);

  Future<FichaColono> ficha(String dni) async =>
      FichaColono.fromJson(await _api.get('/mi/colonos/$dni') as Map<String, dynamic>);
}
