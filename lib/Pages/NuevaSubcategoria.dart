import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Metodos.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:decimal/decimal.dart';
import 'package:quickalert/quickalert.dart';
import 'package:intl/intl.dart'; // Para manejar el formato de fecha
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class NuevaSubcategoria extends StatefulWidget {
  final int idCategoria;
  final String nombreCategoria;
  final Decimal? precioCategoria; // Opcional
  final int idUsuario;
  final int? idMetodo;

  const NuevaSubcategoria({
    Key? key,
    required this.idCategoria,
    required this.nombreCategoria,
    required this.idUsuario,
    this.precioCategoria,
    this.idMetodo,
  }) : super(key: key);

  @override
  State<NuevaSubcategoria> createState() => _NuevaSubcategoriaState();
}

class _NuevaSubcategoriaState extends State<NuevaSubcategoria> {
  final TextEditingController txtnombre = TextEditingController();
  final TextEditingController txtprecio = TextEditingController();
  DateTime? selectedDate;
  List<dynamic> metodos = [];
  int? selectedMetodoId;

  @override
  void initState() {
    super.initState();
    selectedMetodoId = metodos.isNotEmpty ? metodos.first.id : null;
    fnObtenerMetodos(widget.idUsuario);
  }

  // Obtener métodos desde la API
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

        // Filtrar solo los métodos del usuario actual
        metodos = metodos.where((metodo) => metodo.idUsuario == idUsuario).toList();

        print('Métodos filtrados: $metodos'); // Depuración
        setState(() {});
      } else {
        print('Error al obtener los métodos: ${response.statusCode}');
      }
    } catch (e) {
      print('Excepción al obtener los métodos: $e');
    }
  }

  // Mostrar alertas
  void _showAlert(QuickAlertType type, String title, String message) {
    QuickAlert.show(
      context: context,
      type: type,
      title: title,
      text: message,
    );
  }

  // Validar los campos antes de guardar
  bool _validateFields() {
    if (txtnombre.text.isEmpty) {
      _showAlert(QuickAlertType.warning, 'Campos Vacíos', 'El nombre es obligatorio.');
      return false;
    }
    if (txtprecio.text.isEmpty || Decimal.tryParse(txtprecio.text) == null) {
      _showAlert(
          QuickAlertType.warning, 'Campos Vacíos', 'El precio debe ser un número válido.');
      return false;
    }
    if (selectedDate == null) {
      _showAlert(QuickAlertType.warning, 'Campos Vacíos', 'La fecha es obligatoria.');
      return false;
    }
    if (selectedMetodoId == null) {
      _showAlert(QuickAlertType.warning, 'Campos Vacíos', 'Debes seleccionar un método.');
      return false;
    }
    return true;
  }

  // Guardar la nueva subcategoría
  Future<void> _guardarSubcategoria() async {
    if (!_validateFields()) return;

    try {
      final precioDecimal = Decimal.parse(txtprecio.text);

      final response = await http.post(
        Uri.parse('${Ambiente.urlServe}/api/subcategoria/guardar'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({
          'id_c': widget.idCategoria,
          'nombre': txtnombre.text,
          'precio': precioDecimal.toString(),
          'fech': DateFormat('yyyy-MM-dd').format(selectedDate!),
          'id_m': selectedMetodoId,
        }),
      );

      if (response.statusCode == 200) {
        _showAlert(
          QuickAlertType.success,
          '¡Correcto!',
          'Nueva Subcategoría guardada exitosamente.',
        );
      } else {
        _showAlert(QuickAlertType.error, 'Error', 'No se pudo guardar la subcategoría.');
      }
    } catch (e) {
      _showAlert(
        QuickAlertType.error,
        'Error',
        'Ocurrió un error al guardar: $e',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Nueva Subcategoría",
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
                'Categoría: ${widget.nombreCategoria}',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50), // Verde
                ),
              ),
              if (widget.precioCategoria != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Precio Categoría: \$${widget.precioCategoria}',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              TextFormField(
                controller: txtnombre,
                decoration: InputDecoration(
                  labelText: "Nombre de la Subcategoría",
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
                  labelText: "Precio de la Subcategoría",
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
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (pickedDate != null) {
                    setState(() {
                      selectedDate = pickedDate;
                    });
                  }
                },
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
                        selectedDate != null
                            ? DateFormat('dd-MM-yyyy').format(selectedDate!)
                            : 'Seleccionar Fecha',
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
                decoration: InputDecoration(
                  labelText: "Seleccionar Método",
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
                value: selectedMetodoId,
                items: metodos
                    .map((metodo) => DropdownMenuItem<int>(
                  value: metodo.id,
                  child: Text(
                    metodo.tipo,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedMetodoId = value;
                    print('Método seleccionado: $selectedMetodoId');
                  });
                },
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _guardarSubcategoria,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff4CAF50), // Verde
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 18),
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