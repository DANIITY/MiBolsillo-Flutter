import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:decimal/decimal.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';

class ActualizarLimite extends StatefulWidget {
  final int idUsuario;
  final Decimal cantidadActual;
  final int idLimite;

  const ActualizarLimite({
    super.key,
    required this.idUsuario,
    required this.cantidadActual,
    required this.idLimite,
  });

  @override
  _ActualizarLimiteState createState() => _ActualizarLimiteState();
}

class _ActualizarLimiteState extends State<ActualizarLimite> {
  late TextEditingController txtCantidad;
  late Decimal cantidadActual;
  late int idLimite;

  @override
  void initState() {
    super.initState();
    cantidadActual = widget.cantidadActual;
    idLimite = widget.idLimite;
    txtCantidad = TextEditingController(text: cantidadActual.toString());

  }
  Future<void> fnActualizarLimite() async {
    try {
      if (txtCantidad.text.isEmpty) {
        throw Exception('El campo de cantidad no puede estar vacío.');
      }

      final Decimal cantidadDecimal = Decimal.tryParse(txtCantidad.text) ?? Decimal.zero;

      if (cantidadDecimal <= Decimal.zero) {
        throw Exception('La cantidad debe ser mayor que cero.');
      }

      final response = await http.put(
        Uri.parse('${Ambiente.urlServe}/api/limite/$idLimite/actu'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'id_usuario': widget.idUsuario,
          'cantidad': cantidadDecimal.toString(),
        }),
      );

      if (response.statusCode == 200) {
        setState(() {
          cantidadActual = cantidadDecimal;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Límite actualizado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        throw Exception('Error al actualizar el límite.');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al actualizar el límite: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  Future<void> fnEliminarLimite() async {
    try {
      final response = await http.delete(
        Uri.parse('${Ambiente.urlServe}/api/limite/$idLimite/borrar'), // Usa `idLimite` en lugar de `widget.limite.id`
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Límite eliminado correctamente')),
        );
        Navigator.pop(context, true); // Regresar a la pantalla anterior
      } else {
        _mostrarError('Error al eliminar el límite: ${response.body}');
      }
    } catch (e) {
      _mostrarError('Ocurrió un error: $e');
    }
  }

  void _mostrarError(String mensaje) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Actualizar Límite",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Editar Límite",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: txtCantidad,
              decoration: InputDecoration(
                labelText: "Cantidad",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: fnActualizarLimite,
                icon: const Icon(Icons.save),
                label: const Text(
                  "Actualizar",
                  style: TextStyle(fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  backgroundColor: Colors.orange,
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: fnEliminarLimite,
              icon: const Icon(Icons.delete),
              label: const Text("Eliminar"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: fnActualizarLimite,
        child: const Icon(Icons.save),
        backgroundColor: Colors.green,
      ),
    );
  }
}
