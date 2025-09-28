import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';

import 'package:mibolsillo/Pages/NuevaSubcategoria.dart'; // Asegúrate de importar la página de nuevasubcategoria

class ActualizarCategoria extends StatefulWidget {
  final Categorias categoria;

  const ActualizarCategoria({super.key, required this.categoria});

  @override
  State<ActualizarCategoria> createState() => _ActualizarCategoriaState();
}

class _ActualizarCategoriaState extends State<ActualizarCategoria> {
  late TextEditingController txtid;
  late TextEditingController txtnombre;
  late TextEditingController txtid_usuario;

  @override
  void initState() {
    super.initState();
    txtid = TextEditingController(text: widget.categoria.id.toString());
    txtnombre = TextEditingController(text: widget.categoria.nombre);
    txtid_usuario = TextEditingController(text: widget.categoria.id_usuario.toString());
  }

  // Para actualizar
  Future<void> fnActualizarCategoria() async {
    try {
      final response = await http.put(
        Uri.parse('${Ambiente.urlServe}/api/categoria/${widget.categoria.id}/actu'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'nombre': txtnombre.text,
          'id_usuario': int.parse(txtid_usuario.text),
        }),
      );

      if (response.statusCode == 200) {
        print('Categoría actualizada correctamente');
        Navigator.pop(context, true);
      } else {
        print('Error al actualizar la categoría: ${response.statusCode}');
        print('Cuerpo de respuesta: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // Para eliminar
  Future<void> fnEliminarCategoria() async {
    try {
      final response = await http.delete(
        Uri.parse('${Ambiente.urlServe}/api/categoria/${widget.categoria.id}/borrar'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        print('Categoría eliminada correctamente');
        Navigator.pop(context, true);
      } else {
        print('Error al eliminar la categoría: ${response.statusCode}');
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
        title: const Text("Actualizar Categoría"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: txtnombre,
              decoration: const InputDecoration(
                labelText: "Nombre",
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: fnActualizarCategoria,
              child: const Text("Actualizar"),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: fnEliminarCategoria,
              child: const Text("Eliminar"),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NuevaSubcategoria(
                      idCategoria: widget.categoria.id,
                      nombreCategoria: widget.categoria.nombre, // Pasa el nombre de la categoría

                    ),
                  ),
                );
              },
              child: const Text("Nueva Subcategoría"),
            ),
          ],
        ),
      ),
    );
  }
}
