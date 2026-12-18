import '../models/usuario.dart';
import 'api_client.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiClient _api = ApiClient.instance;
  Usuario? usuarioActual;

  Future<Usuario> login(String email, String password) async {
    final data = await _api.post(
      '/auth/login',
      {'email': email, 'password': password},
      auth: false,
    ) as Map<String, dynamic>;

    final token = data['token']?.toString();
    if (token == null || token.isEmpty) {
      throw ApiException('No se recibió el token de autenticación.');
    }

    await _api.setToken(token);
    usuarioActual = Usuario.fromJson(data['usuario'] as Map<String, dynamic>);
    return usuarioActual!;
  }

  Future<void> logout() async {
    usuarioActual = null;
    await _api.clearToken();
  }

  Future<Usuario?> cargarPerfil() async {
    try {
      final data = await _api.get('/auth/perfil') as Map<String, dynamic>;
      usuarioActual = Usuario.fromJson(data['usuario'] as Map<String, dynamic>);
      return usuarioActual;
    } catch (_) {
      await logout();
      return null;
    }
  }

  Future<bool> tieneSesion() async {
    final token = await _api.getToken();
    return token != null && token.isNotEmpty;
  }
}
