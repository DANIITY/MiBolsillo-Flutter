
import 'package:decimal/decimal.dart';

class Limites {
  final int id;
  final Decimal cantidad;
  final int id_usuario;


  Limites(this.id, this.cantidad, this.id_usuario);

  // Constructor para JSON, asegurando la conversión a Decimal y DateTime
  Limites.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        cantidad = Decimal.parse(json['cantidad'].toString()),
        id_usuario = json['id_usuario'];

}
