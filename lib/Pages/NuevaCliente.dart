import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:quickalert/quickalert.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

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
  bool _isLoading = false; // Variable para controlar la animación de carga

  // Función para validar los campos
  bool _validarCampos() {
    if (txtnombre.text.isEmpty ||
        txtcorreo.text.isEmpty ||
        txtemail_verified_at.text.isEmpty ||
        txtpassword.text.isEmpty) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: 'Campos Vacíos',
        text: 'Todos los campos son obligatorios',
      );
      return false;
    }

    // Validar que los correos coincidan
    if (txtcorreo.text != txtemail_verified_at.text) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: 'Correos no coinciden',
        text: 'Los correos deben ser iguales',
      );
      return false;
    }

    // Validar que la contraseña tenga más de 8 caracteres
    if (txtpassword.text.length < 8) {
      QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: 'Contraseña inválida',
        text: 'La contraseña debe tener al menos 8 caracteres',
      );
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Registro de Usuario Nuevo",
          style: GoogleFonts.poppins(
            fontSize: 22,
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
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Icon(
                    Icons.person_add_alt_1,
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
                    "Crea tu cuenta",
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
                    "Por favor llena todos los campos para completar tu registro.",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 30),
                _buildTextField(
                  controller: txtnombre,
                  labelText: "Nombre",
                  icon: Icons.person,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: txtcorreo,
                  labelText: "Correo",
                  icon: Icons.email,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: txtemail_verified_at,
                  labelText: "Verificar Correo",
                  icon: Icons.verified,
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: txtpassword,
                  labelText: "Contraseña",
                  icon: Icons.lock,
                  obscureText: true,
                ),
                const SizedBox(height: 40),
                Center(
                  child: _isLoading
                      ? CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                        const Color(0xff4CAF50)), // Verde
                  )
                      : ElevatedButton(
                    onPressed: () async {
                      // Validar los campos antes de continuar
                      if (!_validarCampos()) {
                        return;
                      }

                      setState(() {
                        _isLoading = true; // Mostrar animación de carga
                      });

                      try {
                        final response = await http.post(
                          Uri.parse(
                              '${Ambiente.urlServe}/api/cliente/guardar'),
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

                        setState(() {
                          _isLoading = false; // Ocultar animación de carga
                        });

                        if (response.statusCode == 200) {
                          QuickAlert.show(
                            context: context,
                            type: QuickAlertType.success,
                            title: '¡Correcto!',
                            text: '¡Genial! Estás registrado.',
                          );
                        } else {
                          QuickAlert.show(
                            context: context,
                            type: QuickAlertType.error,
                            title: 'Error ese correo esta ocupado',
                            text: 'Registra uno nuevo',
                          );
                        }
                      } catch (e) {
                        setState(() {
                          _isLoading = false; // Ocultar animación de carga
                        });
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
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    bool obscureText = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: GoogleFonts.poppins(
            color: const Color(0xff4CAF50), // Verde
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(
              color: Color(0xff4CAF50), // Verde
            ),
          ),
          prefixIcon: Icon(icon, color: const Color(0xff4CAF50)), // Verde
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }
}