import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:quickalert/quickalert.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class NuevoMetodo extends StatefulWidget {
  final int idUsuario;

  const NuevoMetodo({super.key, required this.idUsuario});

  @override
  State<NuevoMetodo> createState() => _NuevoMetodoState();
}

class _NuevoMetodoState extends State<NuevoMetodo> {
  final TextEditingController txtidUsuario = TextEditingController();
  TextEditingController txtTipo = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Nuevo Método",
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xff4CAF50), // Verde
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xffF5F5DC), // Crema
              Color(0xffD2E8D2), // Verde claro
              Color(0xffFFFFE0), // Amarillo claro
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Center(
                child: Icon(
                  Icons.account_balance_wallet,
                  size: 100,
                  color: const Color(0xff4CAF50), // Verde
                  shadows: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  "Ingresa el nombre del método a usar",
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xff4CAF50), // Verde
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 5,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  "Coloca el tipo de método.",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: txtTipo,
                decoration: InputDecoration(
                  labelText: "Nombre del método",
                  labelStyle: GoogleFonts.poppins(
                    color: const Color(0xff4CAF50), // Verde
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xff4CAF50), // Verde
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Color(0xff4CAF50), // Verde
                    ),
                  ),
                  prefixIcon: const Icon(Icons.attach_money, color: Color(0xff4CAF50)), // Verde
                  contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: ElevatedButton(
                  onPressed: () async {
                    if (txtTipo.text.isEmpty) {
                      QuickAlert.show(
                        context: context,
                        type: QuickAlertType.warning,
                        title: 'Campo Vacío',
                        text: 'El nombre del método es obligatorio',
                      );
                      return;
                    }

                    try {
                      final response = await http.post(
                        Uri.parse('${Ambiente.urlServe}/api/metodo/guardar'),
                        headers: <String, String>{
                          'Content-Type': 'application/json; charset=UTF-8',
                        },
                        body: jsonEncode(<String, dynamic>{
                          'tipo': txtTipo.text,
                          'id_usuario': widget.idUsuario,
                        }),
                      );

                      if (response.statusCode == 200) {
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.success,
                          title: '¡Correcto!',
                          text: 'Método guardado con éxito',
                        );
                      } else {
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.error,
                          title: 'Error de conexión',
                          text: 'No se pudo guardar el método',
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
                    backgroundColor: const Color(0xff4CAF50), // Verde
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 18,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 8,
                    shadowColor: Colors.green.withOpacity(0.5),
                  ),
                  child: Text(
                    "Guardar",
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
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