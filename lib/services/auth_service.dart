import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/login_response.dart';
import '../models/user_model.dart';
import '../config/api_config.dart';

class AuthService {
  static const Duration _timeout = Duration(seconds: 30);

  /// Realiza el login del usuario con la base de datos real
  static Future<LoginResponse> login(String username, String password) async {
    print('🔐 AuthService: Iniciando login para usuario: $username');
    print('🌐 AuthService: URL de conexión: ${ApiConfig.loginUrl}');
    
    try {
      // Validar parámetros de entrada
      if (username.trim().isEmpty || password.isEmpty) {
        print('❌ AuthService: Parámetros vacíos');
        return LoginResponse.failure(
          message: 'Usuario y contraseña son requeridos',
        );
      }

      // Preparar datos para enviar al servidor
      final Map<String, dynamic> requestBody = {
        'username': username.trim(),
        'password': password,
      };
      
      print('📤 AuthService: Enviando request: ${json.encode(requestBody)}');

      // Realizar petición HTTP al servidor real
      print('⏳ AuthService: Realizando petición HTTP...');
      final response = await http
          .post(
            Uri.parse(ApiConfig.loginUrl),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: json.encode(requestBody),
          )
          .timeout(_timeout);
          
      print('📥 AuthService: Respuesta recibida - Status: ${response.statusCode}');
      print('📥 AuthService: Respuesta body: ${response.body}');

      // Procesar respuesta del servidor
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        
        // Verificar que tenga token y user
        if (responseData.containsKey('token') && responseData.containsKey('user')) {
          final String token = responseData['token'];
          final Map<String, dynamic> userData = responseData['user'];
          
          // Adaptar los datos del usuario al formato esperado
          final Map<String, dynamic> adaptedUserData = {
            'id': userData['id'],
            'username': userData['username'],
            'email': userData['email'] ?? '${userData['username']}@municipio.gov',
            'full_name': '${userData['nombre']} ${userData['apellido']}',
            'role': 'admin',
            'rol_id': userData['rol_id'],
            'is_active': true,
            'created_at': DateTime.now().toIso8601String(),
            'updated_at': DateTime.now().toIso8601String(),
          };
          
          // Crear el usuario
          final User user = User.fromJson(adaptedUserData);
          
          // Validar que el usuario tenga rol_id = 1 (solo administradores)
          if (user.rolId == 1) {
            print('✅ AuthService: Login exitoso con token: $token');
            print('✅ AuthService: Usuario: ${user.fullName} (rol_id: ${user.rolId})');
            
            return LoginResponse.success(
              user: user,
              token: token,
              message: 'Login exitoso',
            );
          } else {
            print('❌ AuthService: Usuario sin permisos - rol_id: ${user.rolId}');
            return LoginResponse.failure(
              message: 'Acceso denegado: Solo usuarios con rol administrativo (rol_id = 1) pueden ingresar',
            );
          }
        } else {
          print('❌ AuthService: Respuesta sin token o user');
          return LoginResponse.failure(
            message: 'Error en la respuesta del servidor: falta token o datos de usuario',
          );
        }
      } else if (response.statusCode == 401) {
        // Credenciales incorrectas
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          return LoginResponse.failure(
            message: errorData['message'] ?? 'Credenciales incorrectas',
          );
        } catch (e) {
          return LoginResponse.failure(
            message: 'Credenciales incorrectas',
          );
        }
      } else if (response.statusCode == 403) {
        // Usuario no autorizado
        try {
          final Map<String, dynamic> errorData = json.decode(response.body);
          return LoginResponse.failure(
            message: errorData['message'] ?? 'Acceso denegado',
          );
        } catch (e) {
          return LoginResponse.failure(
            message: 'Acceso denegado',
          );
        }
      } else {
        // Otros errores del servidor
        print('❌ AuthService: Error del servidor - Status: ${response.statusCode}');
        return LoginResponse.failure(
          message: 'Error del servidor (${response.statusCode}). Verifica que el servidor esté funcionando.',
        );
      }
    } on SocketException catch (e) {
      print('🔌 AuthService: Error de conexión - $e');
      return LoginResponse.failure(
        message: 'Error de conexión: Verifica que el servidor esté corriendo en localhost:3000',
      );
    } on HttpException catch (e) {
      print('🌐 AuthService: Error HTTP - $e');
      return LoginResponse.failure(
        message: 'Error de red: No se pudo conectar al servidor',
      );
    } on FormatException catch (e) {
      print('📄 AuthService: Error de formato - $e');
      return LoginResponse.failure(
        message: 'Error de formato: Respuesta inválida del servidor',
      );
    } catch (e) {
      print('❌ AuthService: Error inesperado - $e');
      return LoginResponse.failure(
        message: 'Error inesperado: ${e.toString()}',
      );
    }
  }

  /// Método para validar token (para futuras implementaciones)
  static Future<bool> validateToken(String token) async {
    try {
      // Aquí puedes implementar la validación del token con el servidor
      // Por ahora retorna true si el token no está vacío
      return token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Método para logout (para futuras implementaciones)
  static Future<void> logout() async {
    try {
      // Aquí puedes implementar la lógica de logout
      // Por ejemplo, invalidar el token en el servidor
      // y limpiar datos locales
    } catch (e) {
      // Manejar errores de logout si es necesario
    }
  }
}