import 'package:cazuela_chapina_app/models/venta.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class VentasService {
  static const String endpoint = 'Ventas';
  static Future<List<Venta>> getVentas({
    required String fechaInicio,
    required String fechaFin,
    int? sucursalId,
  }) async {
    final queryParams = {'fechaInicio': fechaInicio, 'fechaFin': fechaFin};

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getList(
      endpoint,
      queryParameters: queryParams,
    );

    return data.map<Venta>((e) => Venta.fromJson(e)).toList();
  }

  static Future<Venta> getVenta(int id) async {
    final data = await ApiService.getItem(endpoint, id);
    return Venta.fromJson(data);
  }

  static Future<void> createVenta(Map<String, dynamic> body) async {
    await ApiService.postItem(endpoint, body);
  }
}
