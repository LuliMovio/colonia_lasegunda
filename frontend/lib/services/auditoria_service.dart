import '../models/registro_auditoria.dart';
import 'api_client.dart';

class AuditoriaService {
  AuditoriaService._();
  static final AuditoriaService instance = AuditoriaService._();

  Future<List<RegistroAuditoria>> listar({int? antesDe}) async {
    final filtro = antesDe == null ? '' : '?antesDe=$antesDe';
    final data = await ApiClient.instance.get('/auditoria$filtro') as List<dynamic>;
    return data.map((e) => RegistroAuditoria.fromJson(e as Map<String, dynamic>)).toList();
  }
}
