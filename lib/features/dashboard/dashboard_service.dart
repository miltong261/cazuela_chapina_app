import 'package:cazuela_chapina_app/services/api_service.dart';

class DashboardService {
  static const String endpoint = 'Reportes';

  static Future<Map<String, dynamic>> getVentasResumen({
    required String fechaInicio,
    required String fechaFin,
    String modo = 'mensual',
    int? sucursalId,
  }) async {
    final queryParams = {
      'fechaInicio': fechaInicio,
      'fechaFin': fechaFin,
      'modo': modo,
    };

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/ventas-resumen',
      queryParameters: queryParams,
    );
    return data as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getTamalesMasVendidos({
    required String fechaInicio,
    required String fechaFin,
    int? sucursalId,
  }) async {
    final queryParams = {'fechaInicio': fechaInicio, 'fechaFin': fechaFin};

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/tamales-mas-vendidos',
      queryParameters: queryParams,
    );
    return data;
  }

  static Future<List<dynamic>> getBebidasPreferidasPorHorario({
    required String fechaInicio,
    required String fechaFin,
    int? sucursalId,
  }) async {
    final queryParams = {'fechaInicio': fechaInicio, 'fechaFin': fechaFin};

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/bebidas-preferidas-horario',
      queryParameters: queryParams,
    );
    return data;
  }

  static Future<Map<String, dynamic>> getProporcionPicante({
    required String fechaInicio,
    required String fechaFin,
    int? sucursalId,
  }) async {
    final queryParams = {'fechaInicio': fechaInicio, 'fechaFin': fechaFin};

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/proporcion-picante',
      queryParameters: queryParams,
    );
    return data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getUtilidades({
    required String fechaInicio,
    required String fechaFin,
    int? sucursalId,
  }) async {
    final queryParams = {'fechaInicio': fechaInicio, 'fechaFin': fechaFin};

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/utilidades-por-linea',
      queryParameters: queryParams,
    );
    return data as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getDesperdicioMateriaPrima({
    required String fechaInicio,
    required String fechaFin,
    int? sucursalId,
  }) async {
    final queryParams = {'fechaInicio': fechaInicio, 'fechaFin': fechaFin};

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/desperdicio',
      queryParameters: queryParams,
    );
    return data;
  }

  static Future<Map<String, dynamic>> getResumenLlm({
    String tipo = 'ventas',
    String? fechaInicio,
    String? fechaFin,
    String? modo,
    String? textoExtra,
    int? sucursalId,
  }) async {
    final queryParams = {
      'tipo': tipo,
      if (fechaInicio != null) 'fechaInicio': fechaInicio,
      if (fechaFin != null) 'fechaFin': fechaFin,
      if (modo != null) 'modo': modo,
      if (textoExtra != null) 'textoExtra': textoExtra,
    };

    if (sucursalId != null) {
      queryParams['sucursalId'] = sucursalId.toString();
    }

    final data = await ApiService.getData(
      '$endpoint/resumen-reportes-llm',
      queryParameters: queryParams,
    );
    return data as Map<String, dynamic>;
  }
}
