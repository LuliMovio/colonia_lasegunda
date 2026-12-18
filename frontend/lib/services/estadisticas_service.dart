import '../models/estadisticas.dart';
import 'api_client.dart';

class EstadisticasService {
  EstadisticasService._();
  static final EstadisticasService instance = EstadisticasService._();

  final ApiClient _api = ApiClient.instance;

  Future<Estadisticas> obtener() async {
    final data = await _api.get('/estadisticas') as Map<String, dynamic>;
    return Estadisticas.fromJson(data);
  }
}
