import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mibolsillo/Models/Acuerdos.dart';
import 'package:quickalert/quickalert.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/LoginResponse.dart';
import 'package:mibolsillo/Models/Clientes.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:mibolsillo/Pages/NuevaCliente.dart';
import 'package:mibolsillo/Pages/NuevaPerdida.dart';
import 'home.dart';
import 'package:mibolsillo/Pages/weather_service.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController txtUser = TextEditingController();
  TextEditingController txtPass = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    txtUser.addListener(_updateButtonState);
    txtPass.addListener(_updateButtonState);
  }

  @override
  void dispose() {
    txtUser.removeListener(_updateButtonState);
    txtPass.removeListener(_updateButtonState);
    super.dispose();
  }

  void _updateButtonState() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[
              Color(0xffF5F5DC),
              Color(0xffD2E8D2),
              Color(0xffFFFFE0),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                  const SizedBox(height: 20),
              Image.network(
                'https://raw.githubusercontent.com/JarethCastells/Proyecton-Integradora/refs/heads/main/logo%20innovaweb.ico',
                width: 120,
                height: 120,
              ),
              const SizedBox(height: 20),
              Text(
                'Iniciar Sesión',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50),
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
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
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: TextFormField(
                      controller: txtUser,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        labelText: 'Usuario',
                        labelStyle: GoogleFonts.poppins(
                          color: const Color(0xff4CAF50),
                        ),
                        prefixIcon: const Icon(Icons.person, color: Color(0xff4CAF50)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Container(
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
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: TextFormField(
                      controller: txtPass,
                      obscureText: true,
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        labelText: 'Contraseña',
                        labelStyle: GoogleFonts.poppins(
                            color: const Color(0xff4CAF50)),
                        prefixIcon: const Icon(Icons.lock, color: Color(0xff4CAF50)),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: GestureDetector(
                onTap: () async {
                  if (_isLoading || txtUser.text.isEmpty || txtPass.text.isEmpty) return;

                  setState(() {
                    _isLoading = true;
                  });

                  try {
                    print('Iniciando sesión...');
                    final response = await http.post(
                      Uri.parse('${Ambiente.urlServe}/api/login'),
                      body: jsonEncode(<String, dynamic>{
                        'email': txtUser.text,
                        'password': txtPass.text,
                      }),
                      headers: <String, String>{
                        'Content-Type': 'application/json; charset=UTF-8'
                      },
                    );

                    print('Respuesta del servidor: ${response.statusCode}');
                    print('Cuerpo de la respuesta: ${response.body}');

                    if (response.statusCode == 200) {
                      final loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
                      if (loginResponse.acceso == "ok") {
                        print('Acceso exitoso, redirigiendo...');
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Home(
                              idUsuario: loginResponse.idUsuario,
                              nombreUsuario: loginResponse.nombreUsuario,
                            ),
                          ),
                        );
                      } else {
                        print('Error de login: ${loginResponse.error}');
                        QuickAlert.show(
                          context: context,
                          type: QuickAlertType.error,
                          title: 'Error',
                          text: loginResponse.error,
                        );
                      }
                    } else {
                      print('Error de conexión: ${response.statusCode}');
                      QuickAlert.show(
                        context: context,
                        type: QuickAlertType.error,
                        title: 'Error de conexión',
                        text: 'No se pudo conectar al servidor',
                      );
                    }
                  } catch (e) {
                    print('Excepción atrapada: $e');
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.error,
                      title: 'Error',
                      text: 'Ocurrió un error inesperado',
                    );
                  } finally {
                    setState(() {
                      _isLoading = false;
                    });
                  }
                },
                child: Opacity(
                  opacity: (txtUser.text.isNotEmpty && txtPass.text.isNotEmpty) ? 1.0 : 0.5,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xff4CAF50),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.3),
                          spreadRadius: 2,
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Center(
                      child: _isLoading
                          ? SpinKitFadingCircle(
                        color: Colors.white,
                        size: 30.0,
                      )
                          : Text(
                        'Accesar',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 25),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Nuevacliente(),
                  ),
                );
              },
              child: Text(
                "Registrar usuario",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NuevoPerdida(),
                  ),
                );
              },
              child: Text(
                "Reestablecer contraseña",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Acuerdos(),
                  ),
                );
              },
              child: Text(
                "Acuerdos y Privacidad",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WeatherScreen(),
                  ),
                );
              },
              child: Text(
                "Ver el clima",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50),
                ),
              ),
            ),
              ],
          ),
        ),
      ),
    ),
      ),
    );
  }
}