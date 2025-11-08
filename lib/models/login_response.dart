import 'user_model.dart';

class LoginResponse {
  final bool success;
  final String message;
  final User? user;
  final String? token;

  LoginResponse({
    required this.success,
    required this.message,
    this.user,
    this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'user': user?.toJson(),
      'token': token,
    };
  }

  // Factory constructor for successful login
  factory LoginResponse.success({
    required User user,
    String? token,
    String message = 'Login exitoso',
  }) {
    return LoginResponse(
      success: true,
      message: message,
      user: user,
      token: token,
    );
  }

  // Factory constructor for failed login
  factory LoginResponse.failure({
    required String message,
  }) {
    return LoginResponse(
      success: false,
      message: message,
      user: null,
      token: null,
    );
  }

  @override
  String toString() {
    return 'LoginResponse{success: $success, message: $message, user: $user}';
  }
}