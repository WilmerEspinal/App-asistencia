class AttendanceResponse {
  final bool success;
  final String message;
  final String? error;

  AttendanceResponse({
    required this.success,
    required this.message,
    this.error,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    return AttendanceResponse(
      success: true,
      message: json['message'] ?? 'Marcado ok',
    );
  }

  factory AttendanceResponse.success(String message) {
    return AttendanceResponse(
      success: true,
      message: message,
    );
  }

  factory AttendanceResponse.failure(String error) {
    return AttendanceResponse(
      success: false,
      message: 'Error al marcar asistencia',
      error: error,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (error != null) 'error': error,
    };
  }

  @override
  String toString() {
    return 'AttendanceResponse(success: $success, message: $message, error: $error)';
  }
}
