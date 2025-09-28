import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';
import 'package:mibolsillo/Pages/ActualizarCategoria.dart';
import 'package:mibolsillo/Pages/ActualizarSubcategoria.dart';
import 'package:mibolsillo/Pages/ListaCatSub.dart';
import 'package:mibolsillo/Pages/NuevaCategoria.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Categorias> categorias = [];
  Map<int, List<Subcategorias>> subcategoriasPorCategoria = {};
  Set<int> expandedCategories = {}; // Guardará las categorías expandidas

  void fnObtenerCategorias() async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/categorias'),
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

  void fnObtenerSubcategorias() async {
    final response = await http.get(
      Uri.parse('${Ambiente.urlServe}/api/subcategorias'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      try {
        Iterable mapSubcategorias = jsonDecode(response.body);
        List<Subcategorias> todasSubcategorias = List<Subcategorias>.from(
          mapSubcategorias.map((model) => Subcategorias.fromJson(model)),
        );

        subcategoriasPorCategoria = {
          for (var categoria in categorias)
            categoria.id: todasSubcategorias
                .where((sub) => sub.id_c == categoria.id)
                .toList()
        };
        setState(() {});
      } catch (e) {
        print('Error al convertir las subcategorías: $e');
      }
    } else {
      print('Error al obtener las subcategorías: ${response.statusCode}');
    }
  }

  Widget _listViewCategorias() {
    return ListView.builder(
      itemCount: categorias.length,
      itemBuilder: (context, index) {
        final categoria = categorias[index];
        final subcategorias = subcategoriasPorCategoria[categoria.id] ?? [];
        final isExpanded = expandedCategories.contains(categoria.id);

        return Column(
          children: [
            ListTile(
              title: Text(categoria.nombre),
              trailing: IconButton(
                icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
                onPressed: () {
                  setState(() {
                    if (isExpanded) {
                      expandedCategories.remove(categoria.id);
                    } else {
                      expandedCategories.add(categoria.id);
                    }
                  });
                },
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ActualizarCategoria(categoria: categoria),
                  ),
                );
              },
            ),
            if (isExpanded)
              ...subcategorias.map((subcategoria) {
                return ListTile(
                  title: Padding(
                    padding: const EdgeInsets.only(left: 20.0),
                    child: Text(
                      '${subcategoria.nombre} - \$${subcategoria.precio.toString()}',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ActualizarSubcategoria(
                          subcategoria: subcategoria,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fnObtenerCategorias();
    fnObtenerSubcategorias();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Categorías y Subcategorías"),
      ),
      body: Column(
        children: [
          Expanded(
            child: categorias.isNotEmpty
                ? _listViewCategorias()
                : const Center(child: CircularProgressIndicator()),
          ),
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Listacatsub(
                      categorias: [], // Pasa la lista de categorías real si la tienes
                      subcategorias: [], // Pasa la lista de subcategorías real si la tienes
                    ),
                  ),
                );
              },
              child: const Text("Ver mis gastos"),
            ),
          ),
          const SizedBox(height: 16), // Espacio debajo del botón
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Nuevacategoria()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
