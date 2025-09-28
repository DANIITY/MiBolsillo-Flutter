

class Perdidas{
  final int id;
  final String correo;

  Perdidas(this.id, this.correo);

  Perdidas.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        correo = json['correo'];
}