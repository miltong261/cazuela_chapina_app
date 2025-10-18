import 'package:cazuela_chapina_app/models/usuario.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class UsuariosService {
  static const String endpoint = 'Usuarios';

  static Future<List<Usuario>> getUsuarios() async {
    final data = await ApiService.getList(endpoint);
    return data.map<Usuario>((e) => Usuario.fromJson(e)).toList();
  }

  static Future<void> createUsuario(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }

  static Future<void> updateUsuario(int id, Map<String, dynamic> body) async {
    await ApiService.putItem(endpoint, id, body);
  }

  static Future<void> deleteUsuario(int id) async {
    await ApiService.deleteItem(endpoint, id);
  }
}
