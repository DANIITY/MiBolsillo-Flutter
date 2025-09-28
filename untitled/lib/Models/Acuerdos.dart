import 'package:flutter/material.dart';

class Acuerdos extends StatelessWidget {
  const Acuerdos({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acuerdos y Privacidad'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Acuerdos y Privacidad',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '1. Uso de la información:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'La información proporcionada será utilizada únicamente con fines de registro y no será compartida con terceros sin su consentimiento previo.',
            ),
            const SizedBox(height: 16),
            const Text(
              '2. Responsabilidad del usuario:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'El usuario es responsable de la veracidad de los datos ingresados en este formulario. Datos incorrectos pueden llevar a la desactivación de la cuenta.',
            ),
            const SizedBox(height: 16),
            const Text(
              '3. Protección de datos:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Nos comprometemos a proteger su información personal mediante el uso de medidas de seguridad adecuadas.',
            ),
            const SizedBox(height: 16),
            const Text(
              '4. Consentimiento:',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Al continuar con el registro, usted acepta los términos y condiciones aquí descritos.',
            ),
            const SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Regresa a la pantalla anterior
                },
                child: const Text('Aceptar y continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
