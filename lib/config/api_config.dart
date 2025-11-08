class ApiConfig {
  // Configuración para emulador Android
 // static const String _host = '192.168.3.47';
  static const String _host = '192.168.3.47';
  static const String _port = '3000';
  
  // URL base de la API
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  
  
  // Endpoints
  static const String loginEndpoint = '/auth/login';
  static const String attendanceEndpoint = '/asistencias/marcar';
  static const String todayAttendanceEndpoint = '/asistencias/hoy';
  
  // URL completa para login
  static String get loginUrl => '$baseUrl$loginEndpoint';
  
  // URL completa para marcar asistencia
  static String get attendanceUrl => '$baseUrl$attendanceEndpoint';
  
  // URL completa para obtener asistencias del día
  static String get todayAttendanceUrl => '$baseUrl$todayAttendanceEndpoint';
  
  // Método para obtener información de configuración
  static String getConfigInfo() {
    return '''
Configuración actual: $baseUrl
Endpoint de login: $loginUrl

Host: $_host (emulador Android Studio)
Puerto: $_port
Validación: Solo usuarios con rol_id = 1

URL completa: http://192.168.3.47:3000/api/auth/login

Para otros entornos, cambia _host en api_config.dart:
- Emulador Android: 192.168.3.47
- iOS Simulator: 192.168.3.47  
- Dispositivo físico: Tu IP local (ej: 192.168.1.100)
- Web/Desktop: localhost

Verifica que tu servidor esté corriendo en localhost:$_port
    ''';
  }
}
