import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:quickalert/quickalert.dart';
import 'package:decimal/decimal.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class NuevoLimite extends StatefulWidget {
  final int idUsuario;

  const NuevoLimite({super.key, required this.idUsuario});

  @override
  State<NuevoLimite> createState() => _NuevoLimiteState();
}

class _NuevoLimiteState extends State<NuevoLimite> {
  TextEditingController txtCantidad = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Nuevo Límite",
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
                  "Establecer Límite",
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
                  "Define un monto para el nuevo límite.",
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 30),
              TextFormField(
                controller: txtCantidad,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Monto del Límite",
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
                    if (txtCantidad.text.isEmpty) {
                      QuickAlert.show(
                        context: context,
                        type: QuickAlertType.warning,
                        title: 'Campo Vacío',
                        text: 'El monto del límite es obligatorio',
                      );
                      return;
                    }

                    try {
                      // Parseamos la cantidad a Decimal para validar
                      final cantidad = Decimal.parse(txtCantidad.text);

                      final response = await http.post(
                        Uri.parse('${Ambiente.urlServe}/api/limite/guardar'),
                        headers: <String, String>{
                          'Content-Type': 'application/json; charset=UTF-8',
                        },
                        body: jsonEncode(<String, dynamic>{
                          'cantidad': cantidad.toString(),
                          'id_usuario': widget.idUsuario,
                        }),
                      );

                      if (response.statusCode == 200) {
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.success,
                          title: '¡Correcto!',
                          text: 'Límite guardado con éxito',
                        );
                      } else {
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.error,
                          title: 'Error de conexión',
                          text: 'No se pudo guardar el límite',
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