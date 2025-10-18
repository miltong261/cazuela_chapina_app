import 'package:cazuela_chapina_app/models/bebida.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class BebidasService {
  static const String endpoint = 'Bebidas';

  static Future<List<Bebida>> getBebidas() async {
    final data = await ApiService.getList(endpoint);
    return data.map<Bebida>((e) => Bebida.fromJson(e)).toList();
  }

  static Future<void> createBebida(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }

  static Future<void> updateBebida(int id, Map<String, dynamic> body) async {
    await ApiService.putItem(endpoint, id, body);
  }

  static Future<void> deleteBebida(int id) async {
    await ApiService.deleteItem(endpoint, id);
  }
}
