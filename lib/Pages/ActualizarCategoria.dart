import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Pages/NuevaSubcategoria.dart';
import 'package:mibolsillo/Pages/NuevaMetodo.dart'; // Asegúrate de importar esta página
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class ActualizarCategoria extends StatefulWidget {
  final Categorias categoria;

  const ActualizarCategoria({super.key, required this.categoria});

  @override
  State<ActualizarCategoria> createState() => _ActualizarCategoriaState();
}

class _ActualizarCategoriaState extends State<ActualizarCategoria> {
  late TextEditingController txtid;
  late TextEditingController txtnombre;
  late TextEditingController txtid_usuario;

  @override
  void initState() {
    super.initState();
    txtid = TextEditingController(text: widget.categoria.id.toString());
    txtnombre = TextEditingController(text: widget.categoria.nombre);
    txtid_usuario = TextEditingController(text: widget.categoria.id_usuario.toString());
  }

  Future<void> fnActualizarCategoria() async {
    try {
      final response = await http.put(
        Uri.parse('${Ambiente.urlServe}/api/categoria/${widget.categoria.id}/actu'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'nombre': txtnombre.text,
          'id_usuario': int.parse(txtid_usuario.text),
        }),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Categoría actualizada correctamente')),
        );
        Navigator.pop(context, true);
      } else {
        _mostrarError('Error al actualizar la categoría: ${response.body}');
      }
    } catch (e) {
      _mostrarError('Ocurrió un error: $e');
    }
  }

  Future<void> fnEliminarCategoria() async {
    try {
      final response = await http.delete(
        Uri.parse('${Ambiente.urlServe}/api/categoria/${widget.categoria.id}/borrar'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Categoría eliminada correctamente')),
        );
        Navigator.pop(context, true);
      } else {
        _mostrarError('Error al eliminar la categoría: ${response.body}');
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
        title: Text(
          "Actualizar Categoría",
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
                  Icons.category_outlined,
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
              TextFormField(
                controller: txtnombre,
                decoration: InputDecoration(
                  labelText: "Nombre de la Categoría",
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
                  prefixIcon: const Icon(Icons.text_fields, color: Color(0xff4CAF50)), // Verde
                  contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                ),
              ),
              const SizedBox(height: 30),
              Center(
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: fnActualizarCategoria,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: Text(
                        "Actualizar",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff4CAF50), // Verde
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: fnEliminarCategoria,
                      icon: const Icon(Icons.delete, color: Colors.white),
                      label: Text(
                        "Eliminar",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NuevoMetodo(idUsuario: widget.categoria.id_usuario),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: Text(
                        "Nuevo Método de Pago",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff4CAF50), // Verde
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NuevaSubcategoria(
                              idCategoria: widget.categoria.id,
                              nombreCategoria: widget.categoria.nombre,
                              idUsuario: widget.categoria.id_usuario,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: Text(
                        "Nueva Subcategoría",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff4CAF50), // Verde
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}