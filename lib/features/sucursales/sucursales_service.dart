import 'package:cazuela_chapina_app/models/sucursal.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class SucursalesService {
  static const String endpoint = 'Sucursales';

  static Future<List<Sucursal>> getSucursales() async {
    final data = await ApiService.getList(endpoint);
    return data.map<Sucursal>((e) => Sucursal.fromJson(e)).toList();
  }

  static Future<void> createSucursal(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }

  static Future<void> updateSucursal(int id, Map<String, dynamic> body) async {
    await ApiService.putItem(endpoint, id, body);
  }

  static Future<void> deleteSucursal(int id) async {
    await ApiService.deleteItem(endpoint, id);
  }
}
