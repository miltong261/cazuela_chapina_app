import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const baseUrl = 'http://localhost:5257/api';

  // ========== AUTH ==========
  static Future<bool> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    // debugPrint('url: $url');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final token = data['token'];
      final prefs = await SharedPreferences.getInstance();

      await prefs.setString('token', token);

      return true;
    }

    return false;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, dynamic>?> fetchMe() async {
    final token = await getToken();

    if (token == null) return null;

    final url = Uri.parse('$baseUrl/auth/me');
    final response = await http.get(url, headers: _headers(token));

    // debugPrint('url: $url');

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      await logout();

      return null;
    }
  }

  // ========== CRUD ==========
  static Future<List<dynamic>> getList(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final token = await getToken();

    Uri url;
    if (queryParameters != null) {
      url = Uri.parse('$baseUrl/$endpoint').replace(
        queryParameters: queryParameters.map(
          (k, v) => MapEntry(k, v.toString()),
        ),
      );
    } else {
      url = Uri.parse('$baseUrl/$endpoint');
    }

    // debugPrint('url: $url');

    final response = await http.get(url, headers: _headers(token));

    if (response.statusCode == 200) return jsonDecode(response.body);
    if (response.statusCode == 401) {
      await logout();
      throw Exception('Sesión expirada. Inicie sesión nuevamente.');
    }
    throw Exception('Error al obtener lista de $endpoint');
  }

  static Future<Map<String, dynamic>> getItem(String endpoint, int id) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/$endpoint/$id');
    final response = await http.get(url, headers: _headers(token));

    // debugPrint('url: $url');

    if (response.statusCode == 200) return jsonDecode(response.body);
    if (response.statusCode == 401) {
      await logout();
      throw Exception('Sesión expirada. Inicie sesión nuevamente.');
    }
    throw Exception('Error al obtener item $id de $endpoint');
  }

  static Future<Map<String, dynamic>> postItem(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/$endpoint');

    // debugPrint('url: $url');

    final response = await http.post(
      url,
      headers: _headers(token),
      body: jsonEncode(body),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else if (response.statusCode == 401) {
      await logout();
      throw Exception('Sesión expirada. Inicie sesión nuevamente.');
    } else {
      throw Exception('Error al crear item en $endpoint');
    }
  }

  static Future<Map<String, dynamic>> putItem(
    String endpoint,
    int id,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/$endpoint/$id');
    final response = await http.put(
      url,
      headers: _headers(token),
      body: jsonEncode(body),
    );

    // debugPrint('url: $url');

    if (response.statusCode == 200) return jsonDecode(response.body);
    if (response.statusCode == 401) {
      await logout();
      throw Exception('Sesión expirada. Inicie sesión nuevamente.');
    }
    throw Exception('Error al actualizar item en $endpoint');
  }

  static Future<void> deleteItem(String endpoint, int id) async {
    final token = await getToken();
    final url = Uri.parse('$baseUrl/$endpoint/$id');
    final response = await http.delete(url, headers: _headers(token));

    debugPrint('data: $url');

    if (response.statusCode == 401) {
      await logout();
      throw Exception('Sesión expirada. Inicie sesión nuevamente.');
    }

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al eliminar item $id en $endpoint');
    }
  }

  static Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  // ========== DASHBOARD ==========
  static Future<dynamic> getData(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final token = await ApiService.getToken();
    final url = Uri.parse('${ApiService.baseUrl}/$endpoint').replace(
      queryParameters: queryParameters?.map(
        (k, v) => MapEntry(k, v.toString()),
      ),
    );

    // debugPrint('url: $url');

    final response = await http.get(url, headers: ApiService._headers(token));

    if (response.statusCode == 200) return jsonDecode(response.body);
    if (response.statusCode == 401) {
      await logout();
      throw Exception('Sesión expirada. Inicie sesión nuevamente.');
    }
    throw Exception('Error al obtener datos de $endpoint');
  }
}
