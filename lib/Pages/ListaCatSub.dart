import 'dart:async';
import 'package:flutter/material.dart';
import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/Models/Limites.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:intl/intl.dart';
import 'package:mibolsillo/Pages/NuevaLimite.dart';
import 'package:mibolsillo/Pages/ActualizarLimite.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class Listacatsub extends StatefulWidget {
  final int idUsuario;

  const Listacatsub({
    super.key,
    required this.idUsuario,
  });

  @override
  _ListacatsubState createState() => _ListacatsubState();
}

class _ListacatsubState extends State<Listacatsub> {
  List<Subcategorias> subcategorias = [];
  List<Categorias> categorias = [];
  List<Limites> limites = [];
  Map<int, String> metodosMap = {}; // Mapa para almacenar los métodos de pago
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    fnObtenerCategorias(widget.idUsuario);
    fnObtenerSubcategorias(widget.idUsuario);
    fnObtenerLimites(widget.idUsuario);
    fnObtenerMetodos(widget.idUsuario); // Obtener métodos de pago
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fnObtenerCategorias(widget.idUsuario);
      fnObtenerSubcategorias(widget.idUsuario);
      fnObtenerLimites(widget.idUsuario);
      fnObtenerMetodos(widget.idUsuario); // Actualizar métodos de pago
    });
  }

  void fnObtenerCategorias(int idUsuario) async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/categorias?id_usuario=$idUsuario'),
      headers: <String, String>{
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
  }

  void fnObtenerSubcategorias(int idUsuario) async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/subcategorias?id_usuario=$idUsuario'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      try {
        Iterable mapSubcategorias = jsonDecode(response.body);
        subcategorias = List<Subcategorias>.from(
          mapSubcategorias.map((model) => Subcategorias.fromJson(model)),
        );
        setState(() {});
      } catch (e) {
        print('Error al convertir las subcategorías: $e');
      }
    } else {
      print('Error al obtener las subcategorías: ${response.statusCode}');
    }
  }

  void fnObtenerLimites(int idUsuario) async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/limites?id_usuario=$idUsuario'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      Iterable mapLimites = jsonDecode(response.body);
      limites = List<Limites>.from(
        mapLimites.map((model) => Limites.fromJson(model)),
      );
      setState(() {});
    } else {
      print('Error al obtener los límites: ${response.statusCode}');
    }
  }

  void fnObtenerMetodos(int idUsuario) async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/metodos?id_usuario=$idUsuario'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      Iterable mapMetodos = jsonDecode(response.body);
      metodosMap = {
        for (var metodo in mapMetodos)
          metodo['id']: metodo['tipo'], // Mapear id a tipo
      };
      setState(() {});
    } else {
      print('Error al obtener los métodos: ${response.statusCode}');
    }
  }

  Decimal calcularTotalGasto() {
    return subcategorias.fold(
      Decimal.zero,
          (total, item) => total + Decimal.parse(item.precio.toString()),
    );
  }

  String calcularCategoriaMasUtilizada() {
    if (subcategorias.isEmpty || categorias.isEmpty) return 'Sin datos';

    Map<int, int> conteoPorCategoria = {};
    for (var subcategoria in subcategorias) {
      conteoPorCategoria[subcategoria.id_c] =
          (conteoPorCategoria[subcategoria.id_c] ?? 0) + 1;
    }

    final idCategoriaMasUsada = conteoPorCategoria.entries.reduce(
          (a, b) => a.value > b.value ? a : b,
    ).key;

    final categoriaMasUsada = categorias.firstWhere(
          (cat) => cat.id == idCategoriaMasUsada,
      orElse: () => Categorias(0, 'Sin categoría', 0),
    );

    final porcentaje = (conteoPorCategoria[idCategoriaMasUsada]! /
        subcategorias.length *
        100)
        .toStringAsFixed(2);

    return '${categoriaMasUsada.nombre} (${porcentaje}%)';
  }

  // Función para agrupar subcategorías por fecha
  Map<String, List<Subcategorias>> _agruparPorFecha(List<Subcategorias> subcategorias) {
    Map<String, List<Subcategorias>> grupos = {};
    for (var subcategoria in subcategorias) {
      final fecha = DateFormat('yyyy-MM-dd').format(subcategoria.fech);
      if (!grupos.containsKey(fecha)) {
        grupos[fecha] = [];
      }
      grupos[fecha]!.add(subcategoria);
    }
    return grupos;
  }

  @override
  Widget build(BuildContext context) {
    final totalGasto = calcularTotalGasto();
    final categoriaMasUtilizada = calcularCategoriaMasUtilizada();
    final limiteTotal = limites.isNotEmpty ? Decimal.parse(limites.first.cantidad.toString()) : Decimal.zero;
    final sobrepasado = totalGasto > limiteTotal;

    // Agrupar subcategorías por fecha
    final gruposPorFecha = _agruparPorFecha(subcategorias);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Categorías y Subcategorías",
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
        child: categorias.isNotEmpty && subcategorias.isNotEmpty
            ? SingleChildScrollView(
          child: Column(
            children: [
              // Mostrar grupos por fecha
              ...gruposPorFecha.entries.map((entry) {
                final fecha = entry.key;
                final subcategoriasPorFecha = entry.value;

                return ExpansionTile(
                  title: Text(
                    'Fecha: $fecha',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff4CAF50), // Verde
                    ),
                  ),
                  children: subcategoriasPorFecha.map((subcategoria) {
                    final categoria = categorias.firstWhere(
                          (cat) => cat.id == subcategoria.id_c,
                      orElse: () => Categorias(0, 'Sin categoría', 0),
                    );
                    final metodo = metodosMap[subcategoria.id_m] ?? 'Desconocido';

                    return Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                      margin: const EdgeInsets.all(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subcategoria.nombre,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xff4CAF50), // Verde
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Categoría: ${categoria.nombre}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${subcategoria.precio.toString()}',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Método: $metodo',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: Colors.blueAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              }).toList(),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Total Gastado: \$${totalGasto.toString()}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xff4CAF50), // Verde
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      'Límite Total: \$${limiteTotal.toString()}',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: sobrepasado ? Colors.red : Colors.green,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (sobrepasado)
                      Text(
                        '¡Has sobrepasado el límite permitido!',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    const SizedBox(height: 16),
                    Text(
                      'Categoría más utilizada: $categoriaMasUtilizada',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ActualizarLimite(
                              idUsuario: widget.idUsuario,
                              cantidadActual: totalGasto,
                              idLimite: limites.isNotEmpty ? limites.first.id : 0,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.list, color: Colors.white),
                      label: Text(
                        "Actualizar Límite",
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff4CAF50), // Verde
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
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
        )
            : const Center(
          child: CircularProgressIndicator(
            color: Color(0xff4CAF50), // Verde
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NuevoLimite(
                idUsuario: widget.idUsuario,
              ),
            ),
          );
        },
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: const Color(0xff4CAF50), // Verde
        elevation: 5,
      ),
    );
  }
}