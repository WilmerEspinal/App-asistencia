import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import 'dart:convert';

class TokenService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  /// Guarda el token de autenticación
  static Future<bool> saveToken(String token) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool result = await prefs.setString(_tokenKey, token);
      print('💾 TokenService: Token guardado: ${result ? 'exitoso' : 'falló'}');
      return result;
    } catch (e) {
      print('❌ TokenService: Error guardando token: $e');
      return false;
    }
  }

  /// Obtiene el token de autenticación guardado
  static Future<String?> getToken() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString(_tokenKey);
      print('🔑 TokenService: Token obtenido: ${token != null ? 'encontrado' : 'no encontrado'}');
      return token;
    } catch (e) {
      print('❌ TokenService: Error obteniendo token: $e');
      return null;
    }
  }

  /// Guarda los datos del usuario
  static Future<bool> saveUser(User user) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String userJson = jsonEncode(user.toJson());
      final bool result = await prefs.setString(_userKey, userJson);
      print('💾 TokenService: Usuario guardado: ${result ? 'exitoso' : 'falló'}');
      return result;
    } catch (e) {
      print('❌ TokenService: Error guardando usuario: $e');
      return false;
    }
  }

  /// Obtiene los datos del usuario guardado
  static Future<User?> getUser() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? userJson = prefs.getString(_userKey);
      if (userJson != null) {
        final Map<String, dynamic> userData = jsonDecode(userJson);
        final User user = User.fromJson(userData);
        print('👤 TokenService: Usuario obtenido: ${user.username}');
        return user;
      }
      print('👤 TokenService: Usuario no encontrado');
      return null;
    } catch (e) {
      print('❌ TokenService: Error obteniendo usuario: $e');
      return null;
    }
  }

  /// Verifica si hay una sesión activa (token y usuario guardados)
  static Future<bool> hasActiveSession() async {
    try {
      final String? token = await getToken();
      final User? user = await getUser();
      final bool hasSession = token != null && user != null;
      print('🔍 TokenService: Sesión activa: ${hasSession ? 'sí' : 'no'}');
      return hasSession;
    } catch (e) {
      print('❌ TokenService: Error verificando sesión: $e');
      return false;
    }
  }

  /// Limpia todos los datos de autenticación (logout)
  static Future<bool> clearSession() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final bool tokenRemoved = await prefs.remove(_tokenKey);
      final bool userRemoved = await prefs.remove(_userKey);
      final bool success = tokenRemoved && userRemoved;
      print('🗑️ TokenService: Sesión limpiada: ${success ? 'exitoso' : 'falló'}');
      return success;
    } catch (e) {
      print('❌ TokenService: Error limpiando sesión: $e');
      return false;
    }
  }

  /// Obtiene información de la sesión actual
  static Future<Map<String, dynamic>?> getSessionInfo() async {
    try {
      final String? token = await getToken();
      final User? user = await getUser();
      
      if (token != null && user != null) {
        return {
          'token': token,
          'user': user,
          'hasSession': true,
        };
      }
      return {
        'token': null,
        'user': null,
        'hasSession': false,
      };
    } catch (e) {
      print('❌ TokenService: Error obteniendo info de sesión: $e');
      return null;
    }
  }
}
