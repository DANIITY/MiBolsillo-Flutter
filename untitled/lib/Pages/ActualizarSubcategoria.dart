import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:decimal/decimal.dart';
import 'nuevasubcategoria.dart';

class ActualizarSubcategoria extends StatefulWidget {
  final Subcategorias subcategoria;

  const ActualizarSubcategoria({super.key, required this.subcategoria});

  @override
  State<ActualizarSubcategoria> createState() => _ActualizarSubcategoriaState();
}

class _ActualizarSubcategoriaState extends State<ActualizarSubcategoria> {
  late TextEditingController txtnombre;
  late TextEditingController txtprecio;
  List<Categorias> categorias = [];
  int? selectedCategoriaId;

  @override
  void initState() {
    super.initState();
    txtnombre = TextEditingController(text: widget.subcategoria.nombre);
    txtprecio = TextEditingController(text: widget.subcategoria.precio.toString());
    selectedCategoriaId = widget.subcategoria.id_c; // Categoría inicial de la subcategoría
    fnObtenerCategorias(); // Llama al método para obtener las categorías
  }

  // Método para obtener categorías
  void fnObtenerCategorias() async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/categorias'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      Iterable mapCategorias = jsonDecode(response.body);
      categorias = List<Categorias>.from(
        mapCategorias.map((model) => Categorias.fromJson(model)),
      );
      setState(() {}); // Actualiza la UI con las categorías obtenidas
    } else {
      print('Error al obtener las categorías: ${response.statusCode}');
    }
  }

  // Método para actualizar la subcategoría
  Future<void> fnActualizarSubcategoria() async {
    try {
      final Decimal precioDecimal = Decimal.parse(txtprecio.text);

      final response = await http.put(
        Uri.parse('${Ambiente.urlServe}/api/subcategoria/${widget.subcategoria.id}/actu'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'id_c': selectedCategoriaId,
          'nombre': txtnombre.text,
          'precio': precioDecimal.toString(),
        }),
      );

      if (response.statusCode == 200) {
        print('SubCategoría actualizada correctamente');
        Navigator.pop(context, true);
      } else {
        print('Error al actualizar la subcategoría: ${response.statusCode}');
        print('Cuerpo de respuesta: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // Método para eliminar la subcategoría
  Future<void> fnEliminarSubcategoria() async {
    try {
      final response = await http.delete(
        Uri.parse('${Ambiente.urlServe}/api/subcategoria/${widget.subcategoria.id}/borrar'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        print('SubCategoría eliminada correctamente');
        Navigator.pop(context, true);
      } else {
        print('Error al eliminar la subcategoría: ${response.statusCode}');
        print('Cuerpo de respuesta: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Actualizar Subcategoría"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: selectedCategoriaId,
              items: categorias.map((categoria) {
                return DropdownMenuItem<int>(
                  value: categoria.id,
                  child: Text(categoria.nombre),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategoriaId = value;
                });
              },
              decoration: const InputDecoration(
                labelText: "Selecciona una categoría",
              ),
            ),
            TextFormField(
              controller: txtnombre,
              decoration: const InputDecoration(
                labelText: "Nombre",
              ),
            ),
            TextFormField(
              controller: txtprecio,
              decoration: const InputDecoration(
                labelText: "Precio",
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: fnActualizarSubcategoria,
              child: const Text("Actualizar"),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: fnEliminarSubcategoria,
              child: const Text("Eliminar"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
