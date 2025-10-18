import 'package:cazuela_chapina_app/models/combo.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class CombosService {
  static const String endpoint = 'Combos';

  static Future<List<Combo>> getCombos() async {
    final data = await ApiService.getList(endpoint);
    return data.map<Combo>((e) => Combo.fromJson(e)).toList();
  }

  static Future<void> createCombo(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }

  static Future<void> updateCombo(int id, Map<String, dynamic> body) async {
    await ApiService.putItem(endpoint, id, body);
  }

  static Future<void> deleteCombo(int id) async {
    await ApiService.deleteItem(endpoint, id);
  }
}
