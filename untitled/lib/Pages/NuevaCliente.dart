import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:quickalert/quickalert.dart';


class Nuevacliente extends StatefulWidget {
  const Nuevacliente({super.key});

  @override
  State<Nuevacliente> createState() => _NuevaclienteState();
}

class _NuevaclienteState extends State<Nuevacliente> {

  TextEditingController txtnombre = TextEditingController();
  TextEditingController txtcorreo = TextEditingController();
  TextEditingController txtemail_verified_at = TextEditingController();
  TextEditingController txtpassword = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registro de Usuario Nuevo"),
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
              controller: txtcorreo,
              decoration: const InputDecoration(
                labelText: "Correo",
              ),
            ),
            TextFormField(
              controller: txtemail_verified_at,
              decoration: const InputDecoration(
                labelText: "Verificar Correo",
              ),
            ),
            TextFormField(
              controller: txtpassword,
              decoration: const InputDecoration(
                labelText: "Tu contraseña",
              ),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () async {
                if (txtnombre.text.isEmpty || txtcorreo.text.isEmpty || txtemail_verified_at.text.isEmpty || txtpassword.text.isEmpty) {
                  print('Todos los campos son obligatorios');
                  return;
                }

                try {
                  final response = await http.post(
                    Uri.parse('${Ambiente.urlServe}/api/cliente/guardar'),
                    headers: <String, String>{
                      'Content-Type': 'application/json; charset=UTF-8',
                    },
                    body: jsonEncode(<String, dynamic>{
                      'nombre': txtnombre.text,
                      'correo': txtcorreo.text,
                      'email_verified_at': txtemail_verified_at.text,
                      'password': txtpassword.text,
                    }),
                  );

                  if (response.statusCode == 200) {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.success,
                      title: 'Correcto',
                      text: '!Genial Estas Registrado!',
                    );

                  }else {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.error,
                      title: 'Error de conexión',
                      text: 'No se pudo conectar al servidor',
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
