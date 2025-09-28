import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Metodos.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart'; // Para manejar el formato de fecha
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class ActualizarSubcategoria extends StatefulWidget {
  final Subcategorias subcategoria;
  final int idUsuario;

  const ActualizarSubcategoria({
    super.key,
    required this.subcategoria,
    required this.idUsuario,
  });

  @override
  State<ActualizarSubcategoria> createState() => _ActualizarSubcategoriaState();
}

class _ActualizarSubcategoriaState extends State<ActualizarSubcategoria> {
  late TextEditingController txtnombre;
  late TextEditingController txtprecio;
  late DateTime selectedDate; // Variable para la fecha seleccionada.
  List<Categorias> categorias = [];
  int? selectedCategoriaId;
  List<Metodos> metodos = [];
  int? selectedMetodoId;

  @override
  void initState() {
    super.initState();
    txtnombre = TextEditingController(text: widget.subcategoria.nombre);
    txtprecio = TextEditingController(text: widget.subcategoria.precio.toString());
    selectedDate = widget.subcategoria.fech; // Inicializa la fecha con la existente.
    selectedCategoriaId = categorias.isNotEmpty ? categorias.first.id : null;
    selectedMetodoId = metodos.isNotEmpty ? metodos.first.id : null;
    fnObtenerCategorias(widget.idUsuario);
    fnObtenerMetodos(widget.idUsuario);
  }

  void fnObtenerCategorias(int idUsuario) async {
    try {
      final response = await http.get(
        Uri.parse('${Ambiente.urlServe}/api/categorias?id_usuario=$idUsuario'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Iterable mapCategorias = jsonDecode(response.body);
        categorias = List<Categorias>.from(
          mapCategorias.map((model) => Categorias.fromJson(model)),
        );
        setState(() {});
      } else {
        print('Error al obtener las categorías: ${response.statusCode}');
      }
    } catch (e) {
      print('Excepción al obtener las categorías: $e');
    }
  }

  void fnObtenerMetodos(int idUsuario) async {
    try {
      final response = await http.get(
        Uri.parse('${Ambiente.urlServe}/api/metodos?id_usuario=$idUsuario'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Iterable mapMetodos = jsonDecode(response.body);
        metodos = List<Metodos>.from(
          mapMetodos.map((model) => Metodos.fromJson(model)),
        );
        print('Métodos cargados: $metodos'); // Depuración
        setState(() {});
      } else {
        print('Error al obtener los métodos: ${response.statusCode}');
      }
    } catch (e) {
      print('Excepción al obtener los métodos: $e');
    }
  }

  Future<void> fnActualizarSubcategoria() async {
    try {
      final Decimal precioDecimal = Decimal.parse(txtprecio.text);
      final String formattedDate = DateFormat('dd-MM-yyyy').format(selectedDate);

      final response = await http.put(
        Uri.parse('${Ambiente.urlServe}/api/subcategoria/${widget.subcategoria.id}/actu'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'id_c': selectedCategoriaId,
          'nombre': txtnombre.text,
          'precio': precioDecimal.toString(),
          'fech': formattedDate,
          'id_m': selectedMetodoId, // Incluye la fecha formateada.
        }),
      );

      if (response.statusCode == 200) {
        print('SubCategoría actualizada correctamente');
        Navigator.pop(context, true);
      } else {
        print('Error al actualizar la subcategoría: ${response.statusCode}');
        print('Cuerpo de respuesta: ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  // Método para seleccionar fecha.
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (pickedDate != null && pickedDate != selectedDate) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Actualizar Subcategoría",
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
              Text(
                "Editar Subcategoría",
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50), // Verde
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                value: selectedCategoriaId,
                items: categorias.map((categoria) {
                  return DropdownMenuItem<int>(
                    value: categoria.id,
                    child: Text(
                      categoria.nombre,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategoriaId = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: "Selecciona una categoría",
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
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: txtnombre,
                decoration: InputDecoration(
                  labelText: "Nombre",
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
              const SizedBox(height: 20),
              TextFormField(
                controller: txtprecio,
                decoration: InputDecoration(
                  labelText: "Precio",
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
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () => _selectDate(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xff4CAF50)), // Verde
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Fecha seleccionada: ${DateFormat('dd-MM-yyyy').format(selectedDate)}",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.grey[700],
                        ),
                      ),
                      const Icon(Icons.calendar_today, color: Color(0xff4CAF50)), // Verde
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                value: selectedMetodoId,
                items: metodos.map((metodo) {
                  return DropdownMenuItem<int>(
                    value: metodo.id,
                    child: Text(
                      metodo.tipo,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMetodoId = value;
                  });
                },
                decoration: InputDecoration(
                  labelText: "Selecciona un método",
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
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: fnActualizarSubcategoria,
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
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 5,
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