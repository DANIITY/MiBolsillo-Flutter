import 'dart:ffi';
import 'package:decimal/decimal.dart';

class Subcategorias {
  final int id;
  final int id_c;
  final String nombre;
  final Decimal precio;

  Subcategorias(this.id, this.id_c, this.nombre, this.precio);

  // Constructor para JSON, asegurando la conversión a Decimal
  Subcategorias.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        id_c = json['id_c'],
        nombre = json['nombre'],
        precio = Decimal.parse(
            json['precio'].toString()); // Convertir a Decimal
}