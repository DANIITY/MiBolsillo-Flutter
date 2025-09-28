
import 'package:decimal/decimal.dart';

class Subcategorias {
  final int id;
  final int id_c;
  final String nombre;
  final Decimal precio;
  final DateTime fech;
  final int id_m;// Cambiado a DateTime

  Subcategorias(this.id, this.id_c, this.nombre, this.precio, this.fech, this.id_m);

  // Constructor para JSON, asegurando la conversión a Decimal y DateTime
  Subcategorias.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        id_c = json['id_c'],
        nombre = json['nombre'],
        precio = Decimal.parse(json['precio'].toString()),
        fech = DateTime.parse(json['fech']), // Convertir a DateTime
        id_m = json['id_m'];
  // Método para formatear la fecha al estilo deseado (19-01-2025)
  String get formattedDate {
    return "${fech.day.toString().padLeft(2, '0')}-${fech.month.toString().padLeft(2, '0')}-${fech.year}";
  }
}
