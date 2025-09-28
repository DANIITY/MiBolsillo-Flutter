import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/Models/Metodos.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:mibolsillo/Pages/ActualizarCategoria.dart';
import 'package:mibolsillo/Pages/ActualizarSubcategoria.dart';
import 'package:mibolsillo/Pages/ListaCatSub.dart';
import 'package:mibolsillo/Pages/NuevaCategoria.dart';
import 'package:google_fonts/google_fonts.dart'; // Importar Google Fonts

class Home extends StatefulWidget {
  final int idUsuario;
  final String nombreUsuario;

  const Home({
    super.key,
    required this.idUsuario,
    required this.nombreUsuario,
  });

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Categorias> categorias = [];
  Map<int, List<Subcategorias>> subcategoriasPorCategoria = {};
  Set<int> expandedCategories = {};
  Timer? _timer;
  Map<int, String> metodosMap = {};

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

  void fnObtenerSubcategorias(int idUsuario) async {
    try {
      final response = await http.get(
        Uri.parse('${Ambiente.urlServe}/api/subcategorias?id_usuario=$idUsuario'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        Iterable mapSubcategorias = jsonDecode(response.body);
        List<Subcategorias> todasSubcategorias = List<Subcategorias>.from(
          mapSubcategorias.map((model) => Subcategorias.fromJson(model)),
        );

        subcategoriasPorCategoria = {
          for (var categoria in categorias)
            categoria.id: todasSubcategorias
                .where((sub) => sub.id_c == categoria.id)
                .toList(),
        };
        setState(() {});
      } else {
        print('Error al obtener las subcategorías: ${response.statusCode}');
      }
    } catch (e) {
      print('Excepción al obtener las subcategorías: $e');
    }
  }

  void fnObtenerMetodos(int idUsuario) async {
    try {
      final response = await http.get(
        Uri.parse('${Ambiente.urlServe}/api/metodos'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> metodos = jsonDecode(response.body);
        metodosMap = {
          for (var metodo in metodos)
            metodo['id']: metodo['tipo'], // Mapear id a tipo
        };
        setState(() {});
      } else {
        print('Error al obtener los métodos: ${response.statusCode}');
      }
    } catch (e) {
      print('Excepción al obtener los métodos: $e');
    }
  }

  void _startAutoRefresh() {
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      fnObtenerCategorias(widget.idUsuario);
      fnObtenerSubcategorias(widget.idUsuario);
      fnObtenerMetodos(widget.idUsuario);
    });
  }

  @override
  void initState() {
    super.initState();
    fnObtenerCategorias(widget.idUsuario);
    fnObtenerSubcategorias(widget.idUsuario);
    fnObtenerMetodos(widget.idUsuario);
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _listViewCategorias() {
    return ListView.builder(
      itemCount: categorias.length,
      itemBuilder: (context, index) {
        final categoria = categorias[index];
        final subcategorias = subcategoriasPorCategoria[categoria.id] ?? [];
        final isExpanded = expandedCategories.contains(categoria.id);

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          child: ExpansionTile(
            title: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ActualizarCategoria(categoria: categoria),
                  ),
                );
              },
              child: Text(
                categoria.nombre,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50), // Verde
                ),
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.expand_less : Icons.expand_more,
              color: const Color(0xff4CAF50), // Verde
            ),
            onExpansionChanged: (expanded) {
              setState(() {
                if (expanded) {
                  expandedCategories.add(categoria.id);
                } else {
                  expandedCategories.remove(categoria.id);
                }
              });
            },
            children: subcategorias.map((subcategoria) {
              return ListTile(
                title: Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${subcategoria.nombre} - \$${subcategoria.precio.toString()}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Fecha: ${subcategoria.fech}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                      Text(
                        'Tipo de método: ${metodosMap[subcategoria.id_m] ?? "Desconocido"}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ActualizarSubcategoria(
                        subcategoria: subcategoria,
                        idUsuario: widget.idUsuario,
                      ),
                    ),
                  );
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "MiBolsillo :)",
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                "Bienvenid@, ${widget.nombreUsuario}",
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xff4CAF50), // Verde
                ),
              ),
            ),
            Expanded(
              child: categorias.isNotEmpty
                  ? _listViewCategorias()
                  : const Center(
                child: CircularProgressIndicator(
                  color: Color(0xff4CAF50), // Verde
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Listacatsub(
                        idUsuario: widget.idUsuario,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.list, color: Colors.white),
                label: Text(
                  "Ver mis gastos",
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
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Nuevacategoria(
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