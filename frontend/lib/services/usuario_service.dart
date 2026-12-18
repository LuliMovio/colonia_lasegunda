import '../models/usuario.dart';
import 'api_client.dart';

class UsuarioService {
  UsuarioService._();
  static final UsuarioService instance = UsuarioService._();

  final ApiClient _api = ApiClient.instance;

  String _endpoint(String rol) {
    switch (rol) {
      case 'admin':
        return '/admins';
      case 'coordinador':
        return '/coordinadores';
      case 'profesor':
        return '/profesores';
      case 'colono':
        return '/colonos';
      default:
        throw ArgumentError('Rol no soportado: $rol');
    }
  }

  Future<List<Usuario>> listar(String rol) async {
    final data = await _api.get(_endpoint(rol)) as List<dynamic>;
    return data
        .map((e) => Usuario.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Usuario> obtener(String rol, int id) async {
    final data = await _api.get('${_endpoint(rol)}/$id') as Map<String, dynamic>;
    return Usuario.fromJson(data);
  }

  Future<Usuario> crear(String rol, Usuario usuario, String password) async {
    final data = await _api.post(
      _endpoint(rol),
      usuario.toJson(password: password),
    ) as Map<String, dynamic>;
    return Usuario.fromJson(data);
  }

  Future<Usuario> actualizar(String rol, Usuario usuario, {String? password}) async {
    final data = await _api.put(
      '${_endpoint(rol)}/${usuario.id}',
      usuario.toJson(password: password),
    ) as Map<String, dynamic>;
    return Usuario.fromJson(data);
  }

  Future<void> eliminar(String rol, int id) async {
    await _api.delete('${_endpoint(rol)}/$id');
  }
}
