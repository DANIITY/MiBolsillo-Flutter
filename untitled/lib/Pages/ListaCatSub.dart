import 'package:flutter/material.dart';
import 'package:decimal/decimal.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mibolsillo/Models/Categorias.dart';
import 'package:mibolsillo/Models/Subcategorias.dart';
import 'package:mibolsillo/utilerias/ambiente.dart';

class Listacatsub extends StatefulWidget {
  final List<Categorias> categorias;
  final List<Subcategorias> subcategorias;

  Listacatsub({required this.categorias, required this.subcategorias});

  @override
  _ListacatsubState createState() => _ListacatsubState();
}

class _ListacatsubState extends State<Listacatsub> {
  List<Subcategorias> subcategorias = [];
  List<Categorias> categorias = [];

  @override
  void initState() {
    super.initState();
    fnObtenerSubcategorias();
    fnObtenerCategorias();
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

        setState(() {
          subcategorias = todasSubcategorias;
        });
      } catch (e) {
        print('Error al convertir las subcategorías: $e');
      }
    } else {
      print('Error al obtener las subcategorías: ${response.statusCode}');
    }
  }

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

  Decimal calcularTotalGasto() {
    return subcategorias.fold(Decimal.zero, (total, item) => total + item.precio);
  }

  @override
  Widget build(BuildContext context) {
    // Combina subcategorías en una sola lista
    final List<dynamic> items = subcategorias;
    final totalGasto = calcularTotalGasto();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lista de Categorías y Subcategorías"),
      ),
      body: items.isNotEmpty
          ? ListView.builder(
        itemCount: items.length + 1, // Agrega un elemento extra para el total
        itemBuilder: (context, index) {
          if (index == items.length) {
            // Recuadro al final para mostrar el total gastado
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: Colors.black12),
                ),
                child: Text(
                  'Total Gastado: \$${totalGasto.toString()}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final item = items[index];

          // Buscar la categoría correspondiente a la subcategoría
          final categoria = categorias.firstWhere(
                (cat) => cat.id == item.id_c, // Aquí asumo que `id_categoria` es el campo que relaciona
            orElse: () => Categorias(0, 'Sin categoría', 0), // Si no se encuentra, usar un valor por defecto
          );

          return ListTile(
            title: Text(item.nombre), // Nombre de la subcategoría
            subtitle: Text('Categoría: ${categoria.nombre}'), // Nombre de la categoría correspondiente
            trailing: Text('\$${item.precio.toString()}'),
          );
        },
      )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

