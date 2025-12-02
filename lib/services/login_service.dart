import '../models/usuario.dart';
import 'api_service.dart';

class LoginService {
  static Usuario? _currentUser;

  static Usuario? get currentUser => _currentUser;

  static bool get isLoggedIn => _currentUser != null;
  static bool get isAdmin => _currentUser?.rol.toLowerCase() == 'admin';
  static bool get isRecepcionista =>
      _currentUser?.rol.toLowerCase() == 'recepcionista';
  static bool get isDoctor => _currentUser?.rol.toLowerCase() == 'doctor';

  static Future<Map<String, dynamic>> login(
      String correo, String password) async {

    // Ahora enviamos CORREO en lugar de USUARIO
    final res = await ApiService.login(correo, password);

    if (res['success'] == true) {
      final data = res['data'] ?? res;
      _currentUser = Usuario.fromJson(data);
    }

    return res;
  }

  static void logout() {
    _currentUser = null;
  }
}
