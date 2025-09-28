class Cliente {
  final int id;
  final int user_id;
  final String nombre;
  final String correo;
  final String email_verified_at;
  final String password;
  final String additional_field;

  Cliente(
      this.id,
      this.user_id,
      this.nombre,
      this.correo,
      this.email_verified_at,
      this.password,
      this.additional_field,
      );

  Cliente.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        user_id = json['user_id'],
        nombre = json['nombre'],
        correo = json['correo'], // Asegúrate de usar el campo correcto para 'correo'
        email_verified_at = json['email_verified_at'] ?? '', // Valor por defecto si es null
        password = json['password'],
        additional_field = json['additional_field'] ?? ''; // Valor por defecto si es null
}
