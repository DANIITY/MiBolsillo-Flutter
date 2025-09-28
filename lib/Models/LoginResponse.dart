class LoginResponse {
  final String acceso;
  final String error;
  final String token;
  final int idUsuario;
  final String nombreUsuario;

  LoginResponse({
    required this.acceso,
    required this.error,
    required this.token,
    required this.idUsuario,
    required this.nombreUsuario,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      acceso: json['acceso'],
      error: json['error'],
      token: json['token'],
      idUsuario: json['idUsuario'],
      nombreUsuario: json['nombreUsuario'],
    );
  }
}
