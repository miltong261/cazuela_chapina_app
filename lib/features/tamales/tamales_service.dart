import 'package:cazuela_chapina_app/models/tamal.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class TamalesService {
  static const String endpoint = 'Tamales';

  static Future<List<Tamal>> getTamales() async {
    final data = await ApiService.getList(endpoint);
    return data.map<Tamal>((e) => Tamal.fromJson(e)).toList();
  }

  static Future<void> createTamal(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }

  static Future<void> updateTamal(int id, Map<String, dynamic> body) async {
    await ApiService.putItem(endpoint, id, body);
  }

  static Future<void> deleteTamal(int id) async {
    await ApiService.deleteItem(endpoint, id);
  }
}
