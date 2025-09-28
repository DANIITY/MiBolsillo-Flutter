class Metodos {
  final int id;
  final String tipo;
  final int idUsuario; // Asegúrate de que este campo está presente

  Metodos({
    required this.id,
    required this.tipo,
    required this.idUsuario,
  });

  factory Metodos.fromJson(Map<String, dynamic> json) {
    return Metodos(
      id: json['id'],
      tipo: json['tipo'],
      idUsuario: json['id_usuario'], // Verifica que el nombre coincida con la API
    );
  }
}
