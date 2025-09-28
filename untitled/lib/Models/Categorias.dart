class Categorias {
  final int id;
  final String nombre;
  final int id_usuario; // Añadimos el campo id_usuario

  Categorias(this.id, this.nombre, this.id_usuario);

  Categorias.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        nombre = json['nombre'],
        id_usuario = json['id_usuario']; // Aseguramos que también se convierta

// Este getter ya no es necesario
// get id_usuario => null;
}
