import 'package:cazuela_chapina_app/models/rol.dart';
import 'package:cazuela_chapina_app/services/api_service.dart';

class RolesService {
  static const String endpoint = 'Roles';

  static Future<List<Rol>> getRoles() async {
    final data = await ApiService.getList(endpoint);
    return data.map<Rol>((e) => Rol.fromJson(e)).toList();
  }
}
