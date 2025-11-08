import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:app_asistencia/config/api_config.dart';
import 'package:app_asistencia/models/attendance_response.dart';
import 'package:app_asistencia/models/today_attendance.dart';
import 'package:app_asistencia/services/token_service.dart';

class AttendanceService {
  static const int timeoutSeconds = 30;

  /// Tipos de asistencia válidos
  static const String entrada = 'entrada';
  static const String salidaAlmuerzo = 'salida_almuerzo';
  static const String entradaAlmuerzo = 'entrada_almuerzo';
  static const String salida = 'salida';

  /// Marca asistencia en el servidor
  /// 
  /// [tipo] debe ser uno de: 'entrada', 'salida_almuerzo', 'entrada_almuerzo', 'salida'
  /// El token se obtiene automáticamente del almacenamiento local
  static Future<AttendanceResponse> marcarAsistencia({
    required String tipo,
  }) async {
    try {
      // Validar tipo de asistencia
      if (!_isValidAttendanceType(tipo)) {
        return AttendanceResponse.failure(
          'Tipo de asistencia inválido: $tipo'
        );
      }

      // Obtener token del almacenamiento local
      final String? token = await TokenService.getToken();
      
      if (token == null || token.isEmpty) {
        return AttendanceResponse.failure(
          'No hay sesión activa. Inicia sesión nuevamente.'
        );
      }
      
      // Preparar headers con token
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      
      print('🔑 Token obtenido: ${token.substring(0, 20)}...');

      // Obtener información del usuario para incluir en la petición si es necesario
      final user = await TokenService.getUser();
      
      // Preparar body
      final Map<String, dynamic> body = {
        'tipo': tipo,
      };
      
      // Agregar ID del usuario si está disponible (algunos backends lo requieren)
      if (user != null) {
        body['usuario_id'] = user.id;
        print('👤 Usuario ID incluido: ${user.id}');
      }

      print('🚀 Marcando asistencia: $tipo');
      print('📍 URL: ${ApiConfig.attendanceUrl}');
      print('📦 Body: ${jsonEncode(body)}');
      print('🔑 Headers: $headers');

      // Realizar petición HTTP
      final response = await http
          .post(
            Uri.parse(ApiConfig.attendanceUrl),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: timeoutSeconds));

      print('📡 Response status: ${response.statusCode}');
      print('📄 Response body: ${response.body}');

      // Procesar respuesta
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          return AttendanceResponse.fromJson(responseData);
        } catch (e) {
          // Si no se puede parsear JSON, pero el status es 200, asumir éxito
          return AttendanceResponse.success('Asistencia marcada correctamente');
        }
      } else if (response.statusCode == 400) {
        // Intentar obtener el mensaje específico del servidor
        try {
          final Map<String, dynamic> errorData = jsonDecode(response.body);
          final String message = errorData['message'] ?? 'Datos inválidos. Verifica el tipo de asistencia.';
          print('⚠️ Error 400 - Mensaje del servidor: $message');
          return AttendanceResponse.failure(message);
        } catch (e) {
          // Si no se puede parsear, usar mensaje genérico
          print('⚠️ Error 400 - No se pudo parsear respuesta: ${response.body}');
          return AttendanceResponse.failure(
            'Datos inválidos. Verifica el tipo de asistencia.'
          );
        }
      } else if (response.statusCode == 401) {
        return AttendanceResponse.failure(
          'No autorizado. Inicia sesión nuevamente.'
        );
      } else if (response.statusCode == 403) {
        return AttendanceResponse.failure(
          'Acceso denegado. No tienes permisos para marcar asistencia.'
        );
      } else if (response.statusCode == 404) {
        return AttendanceResponse.failure(
          'Servicio no encontrado. Verifica la configuración del servidor.'
        );
      } else {
        return AttendanceResponse.failure(
          'Error del servidor (${response.statusCode}). Intenta nuevamente.'
        );
      }
    } on SocketException {
      return AttendanceResponse.failure(
        'Sin conexión a internet. Verifica tu conexión y el servidor.'
      );
    } on HttpException {
      return AttendanceResponse.failure(
        'Error de conexión HTTP. Verifica la URL del servidor.'
      );
    } on FormatException {
      return AttendanceResponse.failure(
        'Respuesta del servidor en formato inválido.'
      );
    } catch (e) {
      print('❌ Error inesperado: $e');
      return AttendanceResponse.failure(
        'Error inesperado: ${e.toString()}'
      );
    }
  }

  /// Valida si el tipo de asistencia es válido
  static bool _isValidAttendanceType(String tipo) {
    return [entrada, salidaAlmuerzo, entradaAlmuerzo, salida].contains(tipo);
  }

  /// Obtiene el nombre legible del tipo de asistencia
  static String getAttendanceTypeName(String tipo) {
    switch (tipo) {
      case entrada:
        return 'Entrada al trabajo';
      case salidaAlmuerzo:
        return 'Salida a almorzar';
      case entradaAlmuerzo:
        return 'Regreso del almuerzo';
      case salida:
        return 'Salida del trabajo';
      default:
        return 'Tipo desconocido';
    }
  }

  /// Obtiene el ícono correspondiente al tipo de asistencia
  static String getAttendanceTypeIcon(String tipo) {
    switch (tipo) {
      case entrada:
        return '🟢';
      case salidaAlmuerzo:
        return '🟡';
      case entradaAlmuerzo:
        return '🔵';
      case salida:
        return '🔴';
      default:
        return '❓';
    }
  }

  /// Obtiene las asistencias del día actual del usuario
  static Future<TodayAttendanceResponse> obtenerAsistenciasHoy() async {
    try {
      // Obtener token del almacenamiento local
      final String? token = await TokenService.getToken();
      
      if (token == null || token.isEmpty) {
        return TodayAttendanceResponse.failure(
          'No hay sesión activa. Inicia sesión nuevamente.'
        );
      }
      
      // Preparar headers con token
      final Map<String, String> headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      
      print('📅 Obteniendo asistencias del día...');
      print('📍 URL: ${ApiConfig.todayAttendanceUrl}');
      print('🔑 Headers: $headers');

      // Realizar petición HTTP GET
      final response = await http
          .get(
            Uri.parse(ApiConfig.todayAttendanceUrl),
            headers: headers,
          )
          .timeout(const Duration(seconds: timeoutSeconds));

      print('📡 Response status: ${response.statusCode}');
      print('📄 Response body: ${response.body}');

      // Procesar respuesta
      if (response.statusCode == 200) {
        try {
          final Map<String, dynamic> responseData = jsonDecode(response.body);
          return TodayAttendanceResponse.fromJson(responseData);
        } catch (e) {
          print('❌ Error parseando respuesta: $e');
          return TodayAttendanceResponse.failure(
            'Error procesando respuesta del servidor'
          );
        }
      } else if (response.statusCode == 401) {
        return TodayAttendanceResponse.failure(
          'No autorizado. Inicia sesión nuevamente.'
        );
      } else if (response.statusCode == 404) {
        // No hay asistencias para hoy, devolver lista vacía
        return TodayAttendanceResponse.success(
          asistencias: [],
          message: 'No hay asistencias registradas para hoy'
        );
      } else {
        return TodayAttendanceResponse.failure(
          'Error del servidor (${response.statusCode}). Intenta nuevamente.'
        );
      }
    } on SocketException {
      return TodayAttendanceResponse.failure(
        'Sin conexión a internet. Verifica tu conexión y el servidor.'
      );
    } on HttpException {
      return TodayAttendanceResponse.failure(
        'Error de conexión HTTP. Verifica la URL del servidor.'
      );
    } on FormatException {
      return TodayAttendanceResponse.failure(
        'Respuesta del servidor en formato inválido.'
      );
    } catch (e) {
      print('❌ Error inesperado obteniendo asistencias: $e');
      return TodayAttendanceResponse.failure(
        'Error inesperado: ${e.toString()}'
      );
    }
  }
}
