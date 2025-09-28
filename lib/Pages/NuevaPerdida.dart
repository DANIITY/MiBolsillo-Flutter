import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:quickalert/quickalert.dart';
import 'package:decimal/decimal.dart';

class NuevoPerdida extends StatefulWidget {
  const NuevoPerdida({super.key});

  @override
  State<NuevoPerdida> createState() => _NuevoPerdidaState();
}

class _NuevoPerdidaState extends State<NuevoPerdida> {
  TextEditingController txtCorreo = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Pérdida de contraseña",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Icon(
                  Icons.person_add_alt_1,
                  size: 80,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "En este caso se reestablecerá tu contraseña por este medio",
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                "Ingresa tu correo.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: txtCorreo,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Tu correo",
                  labelStyle: TextStyle(color: Colors.green),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.green),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.green),
                  ),
                  prefixIcon: const Icon(Icons.email, color: Colors.green),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    if (txtCorreo.text.isEmpty) {
                      QuickAlert.show(
                        context: context,
                        type: QuickAlertType.warning,
                        title: 'Campo Vacío',
                        text: 'Necesitamos tu correo para esta acción',
                      );
                      return;
                    }

                    try {
                      final correo = txtCorreo.text;

                      final response = await http.post(
                        Uri.parse('${Ambiente.urlServe}/api/perdida/guardar'),
                        headers: <String, String>{
                          'Content-Type': 'application/json; charset=UTF-8',
                        },
                        body: jsonEncode(<String, dynamic>{
                          'correo': txtCorreo.text,
                        }),
                      );

                      if (response.statusCode == 200) {
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.success,
                          title: '¡Perfecto!',
                          text: 'Se enviará un mensaje al correo proporcionado',
                        );
                      } else {
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.error,
                          title: 'Error de conexión',
                          text: 'No se pudo procesar',
                        );
                      }
                    } catch (e) {
                      QuickAlert.show(
                        context: context,
                        type: QuickAlertType.error,
                        title: 'Error',
                        text: 'Ocurrió un error: $e',
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Enviar",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}