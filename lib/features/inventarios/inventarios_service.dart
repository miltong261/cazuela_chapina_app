import 'package:cazuela_chapina_app/models/inventario.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class InventariosService {
  static const String endpoint = 'Inventario';

  static Future<List<Inventario>> getInventario({
    required String fechaInicio,
    required String fechaFin,
  }) async {
    final data = await ApiService.getList(
      endpoint,
      queryParameters: {'fechaInicio': fechaInicio, 'fechaFin': fechaFin},
    );
    return data.map<Inventario>((e) => Inventario.fromJson(e)).toList();
  }

  static Future<void> createInventario(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }

  static Future<void> createMovimiento(Map<String, dynamic> body) async {
    await ApiService.postItem('$endpoint/movimiento', body);
  }

  static Future<List<MovimientoInventario>> getMovimientosInventario(
    int id,
  ) async {
    final data = await ApiService.getList('$endpoint/movimientos/$id');
    return data
        .map<MovimientoInventario>((e) => MovimientoInventario.fromJson(e))
        .toList();
  }
}
