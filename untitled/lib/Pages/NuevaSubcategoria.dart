import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:decimal/decimal.dart';
import 'package:quickalert/quickalert.dart';

class NuevaSubcategoria extends StatefulWidget {
  final int idCategoria;
  final String nombreCategoria;
  final Decimal? precioCategoria; // Cambiado a Decimal

  const NuevaSubcategoria({
    Key? key,
    required this.idCategoria,
    required this.nombreCategoria,
    this.precioCategoria, // Opcional
  }) : super(key: key);

  @override
  State<NuevaSubcategoria> createState() => _NuevaSubcategoriaState();
}

class _NuevaSubcategoriaState extends State<NuevaSubcategoria> {
  TextEditingController txtnombre = TextEditingController();
  TextEditingController txtprecio = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nueva Subcategoría"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Categoría: ${widget.nombreCategoria}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: txtnombre,
              decoration: const InputDecoration(
                labelText: "Nombre de la subcategoría",
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: txtprecio,
              decoration: const InputDecoration(
                labelText: "Precio de la subcategoría",
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                if (txtnombre.text.isEmpty || txtprecio.text.isEmpty) {
                  print('Todos los campos son obligatorios');
                  return;
                }

                try {
                  final precioDecimal = Decimal.parse(txtprecio.text); // Convertimos el precio a Decimal

                  final response = await http.post(
                    Uri.parse('${Ambiente.urlServe}/api/subcategoria/guardar'),
                    headers: <String, String>{
                      'Content-Type': 'application/json; charset=UTF-8',
                    },
                    body: jsonEncode(<String, dynamic>{
                      'id_c': widget.idCategoria,
                      'nombre': txtnombre.text,
                      'precio': precioDecimal.toString(), // Convertimos a String para enviar en JSON
                    }),
                  );

                  if (response.statusCode == 200) {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.success,
                      title: 'Correcto',
                      text: 'Nueva Subcategoria guardada',
                    );

                  } else {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.error,
                      title: 'Error de conexión',
                      text: 'No se pudo guadar subcategoria',
                    );

                  }
                } catch (e) {
                  print('Error: $e');
                }
              },
              child: const Text("Guardar"),
            ),
          ],
        ),
      ),
    );
  }
}
