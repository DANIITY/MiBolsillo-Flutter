import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:quickalert/quickalert.dart';// Asegúrate de importar la clase Ambiente

class Nuevacategoria extends StatefulWidget {
  const Nuevacategoria({super.key});

  @override
  State<Nuevacategoria> createState() => _NuevacategoriaState();
}

class _NuevacategoriaState extends State<Nuevacategoria> {
  TextEditingController txtnombre = TextEditingController();
  TextEditingController txtid_usuario = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Nueva Categoría"),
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
            TextFormField(
              controller: txtid_usuario,
              decoration: const InputDecoration(
                labelText: "ID de usuario",
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                if (txtnombre.text.isEmpty || txtid_usuario.text.isEmpty) {
                  print('Todos los campos son obligatorios');
                  return;
                }

                try {
                  final response = await http.post(
                    Uri.parse('${Ambiente.urlServe}/api/categoria/guardar'),
                    headers: <String, String>{
                      'Content-Type': 'application/json; charset=UTF-8',
                    },
                    body: jsonEncode(<String, dynamic>{
                      'nombre': txtnombre.text,
                      'id_usuario': txtid_usuario.text,
                    }),
                  );

                  if (response.statusCode == 200) {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.success,
                      title: 'Correcto',
                      text: 'Nueva Categoria guardada',
                    );

                  } else {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.error,
                      title: 'Error de conexión',
                      text: 'No se pudo guadar categoria',
                    );

                  }
                } catch (e) {
                  print('Error: $e');
                }
              },
              child: const Text("Guardar"),
            )

          ],
        ),
      ),
    );
  }
}
