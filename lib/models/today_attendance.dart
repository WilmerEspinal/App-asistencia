class TodayAttendance {
  final int? id;
  final String tipo;
  final String fecha;
  final String hora;
  final int usuarioId;

  TodayAttendance({
    this.id,
    required this.tipo,
    required this.fecha,
    required this.hora,
    required this.usuarioId,
  });

  factory TodayAttendance.fromJson(Map<String, dynamic> json) {
    return TodayAttendance(
      id: json['id'] as int?,
      tipo: json['tipo'] as String,
      fecha: json['fecha'] as String,
      hora: json['hora'] as String,
      usuarioId: json['usuario_id'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tipo': tipo,
      'fecha': fecha,
      'hora': hora,
      'usuario_id': usuarioId,
    };
  }

  @override
  String toString() {
    return 'TodayAttendance{id: $id, tipo: $tipo, fecha: $fecha, hora: $hora, usuarioId: $usuarioId}';
  }
}

class TodayAttendanceResponse {
  final bool success;
  final String message;
  final List<TodayAttendance> asistencias;

  TodayAttendanceResponse({
    required this.success,
    required this.message,
    required this.asistencias,
  });

  factory TodayAttendanceResponse.fromJson(Map<String, dynamic> json) {
    print('🔍 Parsing TodayAttendanceResponse JSON: $json');
    
    final bool success = json['success'] as bool? ?? true;
    final String message = json['message'] as String? ?? 'OK';
    
    // Si no hay data o success es false, devolver lista vacía
    if (!success || json['data'] == null) {
      return TodayAttendanceResponse(
        success: success,
        message: message,
        asistencias: [],
      );
    }
    
    final Map<String, dynamic> data = json['data'] as Map<String, dynamic>;
    final List<TodayAttendance> asistencias = [];
    
    // Convertir el formato del servidor al formato esperado por la app
    final int usuarioId = data['usuario_id'] as int? ?? 0;
    final String fecha = _extractDate(data['fecha'] as String?);
    
    // Procesar cada tipo de asistencia (solo si no es null)
    if (data['hora_entrada'] != null && data['hora_entrada'] != '') {
      asistencias.add(TodayAttendance(
        id: data['id'] as int?,
        tipo: 'entrada',
        fecha: fecha,
        hora: _extractTime(data['hora_entrada'] as String),
        usuarioId: usuarioId,
      ));
    }
    
    if (data['hora_salida_almuerzo'] != null && data['hora_salida_almuerzo'] != '') {
      asistencias.add(TodayAttendance(
        id: data['id'] as int?,
        tipo: 'salida_almuerzo',
        fecha: fecha,
        hora: _extractTime(data['hora_salida_almuerzo'] as String),
        usuarioId: usuarioId,
      ));
    }
    
    if (data['hora_entrada_almuerzo'] != null && data['hora_entrada_almuerzo'] != '') {
      asistencias.add(TodayAttendance(
        id: data['id'] as int?,
        tipo: 'entrada_almuerzo',
        fecha: fecha,
        hora: _extractTime(data['hora_entrada_almuerzo'] as String),
        usuarioId: usuarioId,
      ));
    }
    
    if (data['hora_salida'] != null && data['hora_salida'] != '') {
      asistencias.add(TodayAttendance(
        id: data['id'] as int?,
        tipo: 'salida',
        fecha: fecha,
        hora: _extractTime(data['hora_salida'] as String),
        usuarioId: usuarioId,
      ));
    }
    
    print('🔍 Converted ${asistencias.length} asistencias');
    for (final asistencia in asistencias) {
      print('🔍 - ${asistencia.tipo}: ${asistencia.hora}');
    }

    return TodayAttendanceResponse(
      success: success,
      message: message,
      asistencias: asistencias,
    );
  }
  
  /// Extrae la hora de diferentes formatos (ISO timestamp o formato AM/PM)
  static String _extractTime(String timeString) {
    print('🔍 Processing time: "$timeString"');
    
    try {
      // Si es un timestamp ISO (2025-10-07T14:39:32.000Z)
      if (timeString.contains('T') && timeString.contains('Z')) {
        final DateTime dateTime = DateTime.parse(timeString);
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
      }
      
      // Si es formato AM/PM (11:13:56 a. m.)
      if (timeString.toLowerCase().contains('a. m.') || timeString.toLowerCase().contains('p. m.') || 
          timeString.toLowerCase().contains('am') || timeString.toLowerCase().contains('pm')) {
        
        // Normalizar el string para manejar diferentes variaciones
        String normalizedTime = timeString.toLowerCase().trim();
        
        // Verificar si es PM antes de limpiar
        bool isPM = normalizedTime.contains('p. m.') || normalizedTime.contains('pm');
        
        // Limpiar el formato de manera más robusta
        String cleanTime = normalizedTime
            .replaceAll(RegExp(r'\s*a\.\s*m\.?\s*'), '')
            .replaceAll(RegExp(r'\s*p\.\s*m\.?\s*'), '')
            .replaceAll(RegExp(r'\s*am\s*'), '')
            .replaceAll(RegExp(r'\s*pm\s*'), '')
            .trim();
        
        print('🔍 Clean time: "$cleanTime", isPM: $isPM');
        
        // Dividir la hora en partes
        List<String> parts = cleanTime.split(':');
        if (parts.length >= 2) {
          try {
            int hour = int.parse(parts[0].trim());
            int minute = int.parse(parts[1].trim());
            int second = parts.length > 2 ? int.parse(parts[2].trim()) : 0;
            
            print('🔍 Original: $hour:$minute:$second, isPM: $isPM');
            
            // Convertir a formato 24 horas si es PM y no es 12 PM
            if (isPM && hour != 12) {
              hour += 12;
            } else if (!isPM && hour == 12) {
              // 12 AM = 00:00
              hour = 0;
            }
            
            String result = '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}';
            print('🔍 Final result: "$result"');
            return result;
          } catch (parseError) {
            print('❌ Error parsing numbers from: "$cleanTime" - $parseError');
            return '--:--';
          }
        }
      }
      
      // Si ya está en formato correcto (HH:mm:ss), devolverlo tal como está
      if (RegExp(r'^\d{1,2}:\d{2}(:\d{2})?$').hasMatch(timeString)) {
        print('🔍 Already in correct format: "$timeString"');
        return timeString;
      }
      
      print('⚠️ Formato de hora no reconocido: "$timeString"');
      return timeString; // Devolver tal como viene si no se puede parsear
    } catch (e) {
      print('❌ Error parsing time: "$timeString" - $e');
      return '--:--';
    }
  }
  
  /// Extrae la fecha de un timestamp ISO
  static String _extractDate(String? timestamp) {
    if (timestamp == null) return DateTime.now().toIso8601String().split('T')[0];
    try {
      final DateTime dateTime = DateTime.parse(timestamp);
      return '${dateTime.day.toString().padLeft(2, '0')}/${dateTime.month.toString().padLeft(2, '0')}/${dateTime.year}';
    } catch (e) {
      print('Error parsing date: $timestamp - $e');
      return DateTime.now().toIso8601String().split('T')[0];
    }
  }

  factory TodayAttendanceResponse.success({
    required List<TodayAttendance> asistencias,
    String message = 'Asistencias obtenidas correctamente',
  }) {
    return TodayAttendanceResponse(
      success: true,
      message: message,
      asistencias: asistencias,
    );
  }

  factory TodayAttendanceResponse.failure(String message) {
    return TodayAttendanceResponse(
      success: false,
      message: message,
      asistencias: [],
    );
  }

  /// Verifica si un tipo de asistencia específico ya fue marcado
  bool hasAttendanceType(String tipo) {
    return asistencias.any((asistencia) => asistencia.tipo == tipo);
  }

  /// Obtiene la asistencia de un tipo específico
  TodayAttendance? getAttendanceByType(String tipo) {
    try {
      return asistencias.firstWhere((asistencia) => asistencia.tipo == tipo);
    } catch (e) {
      return null;
    }
  }

  /// Obtiene la hora de una asistencia específica
  String? getTimeByType(String tipo) {
    final attendance = getAttendanceByType(tipo);
    final hora = attendance?.hora;
    print('🕐 getTimeByType($tipo): ${hora ?? "null"}');
    return hora;
  }

  @override
  String toString() {
    return 'TodayAttendanceResponse{success: $success, message: $message, asistencias: ${asistencias.length} items}';
  }
}
