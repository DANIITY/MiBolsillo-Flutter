import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mibolsillo/Models/Acuerdos.dart';
import 'package:quickalert/quickalert.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/LoginResponse.dart';
import 'package:mibolsillo/Models/Clientes.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:mibolsillo/Pages/NuevaCliente.dart';
import 'home.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController txtUser = TextEditingController();
  TextEditingController txtPass = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: SingleChildScrollView(
        child: Column( 
          children: [
            Image.network(
              'https://upload.wikimedia.org/wikipedia/commons/6/6d/Windows_Settings_app_icon.png',
              width: 100, // Ancho de la imagen
              height: 100, // Alto de la imagen
            ),
            Padding(
              padding: EdgeInsets.all(40),
              child: TextFormField(
                controller: txtUser,
                decoration: InputDecoration(
                  labelText: 'Usuario',
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(40, 0, 40, 40),
              child: TextFormField(
                controller: txtPass,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                ),
                obscureText: true,
              ),
            ),
            TextButton(
              onPressed: () async {
                final response = await http.post(
                  Uri.parse('${Ambiente.urlServe}/api/login'),
                  body: jsonEncode(<String, dynamic>{
                    'email': txtUser.text, // Aquí se utiliza el valor ingresado
                    'password': txtPass.text // Aquí se utiliza el valor ingresado
                  }),
                  headers: <String, String>{
                    'Content-Type': 'application/json; charset=UTF-8'
                  },
                );

                Map<String, dynamic> responseJson= jsonDecode(response.body);
                final loginResponse = LoginResponse.fromJson(responseJson);
                print(response.body);

                if (response.statusCode == 200) {
                  Map<String, dynamic> responseJson = jsonDecode(response.body);
                  final loginResponse = LoginResponse.fromJson(responseJson);
                  if (loginResponse.acceso == "ok") {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const Home()));
                  } else {
                    QuickAlert.show(
                      context: context,
                      type: QuickAlertType.error,
                      title: 'Error',
                      text: loginResponse.error,
                    );
                  }
                } else {
                  QuickAlert.show(
                    context: context,
                    type: QuickAlertType.error,
                    title: 'Error de conexión',
                    text: 'No se pudo conectar al servidor',
                  );
                }

              },
              child: const Text('Accesar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Nuevacliente(),
                  ),
                );
              },
              child: const Text("Registrar usuario"),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Acuerdos(),
                  ),
                );
              },
              child: const Text("Acuerdos y Privacidad"),
            ),
          ],
        ),
      )

    );
  }
}
