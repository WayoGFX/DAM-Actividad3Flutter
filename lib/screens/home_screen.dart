import 'package:flutter/material.dart';
import '../models/fruta.dart';
import '../services/fruta_service.dart';
import 'detalle_fruta_screen.dart';
import 'agregar_fruta_screen.dart';

class HomeScreen
    extends
        StatefulWidget {
  const HomeScreen({
    Key? key,
  }) : super(
         key: key,
       );

  @override
  State<
    HomeScreen
  >
  createState() => _HomeScreenState();
}

class _HomeScreenState
    extends
        State<
          HomeScreen
        > {
  final FrutaService _frutaService = FrutaService();
  List<
    Fruta
  >
  _frutas = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarFrutas();
  }

  // Cargar las frutas desde la API
  Future<
    void
  >
  _cargarFrutas() async {
    setState(
      () {
        _isLoading = true;
        _error = null;
      },
    );

    try {
      final frutas = await _frutaService.obtenerFrutas();
      setState(
        () {
          _frutas = frutas;
          _isLoading = false;
        },
      );
    } catch (
      e
    ) {
      setState(
        () {
          _error = e.toString();
          _isLoading = false;
        },
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Inventario de Frutas - Eduardo Rodriguez',
        ),
        backgroundColor: Colors.green,
      ),
      // Botón flotante para agregar nuevas frutas
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Navegar a la pantalla de agregar y esperar el resultado
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (
                    context,
                  ) => const AgregarFrutaScreen(),
            ),
          );

          // Si se agregó una fruta, recargar la lista
          if (resultado ==
              true) {
            _cargarFrutas();
          }
        },
        backgroundColor: Colors.green,
        child: const Icon(
          Icons.add,
        ),
      ),
      body: _buildBody(),
    );
  }

  // Construir el cuerpo según el estado (cargando, error, o lista)
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error !=
        null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(
              height: 16,
            ),
            Text(
              'Error: $_error',
            ),
            const SizedBox(
              height: 16,
            ),
            ElevatedButton(
              onPressed: _cargarFrutas,
              child: const Text(
                'Reintentar',
              ),
            ),
          ],
        ),
      );
    }

    if (_frutas.isEmpty) {
      return const Center(
        child: Text(
          'No hay frutas en el inventario',
        ),
      );
    }

    // Mostrar lista de frutas
    return RefreshIndicator(
      onRefresh: _cargarFrutas,
      child: ListView.builder(
        itemCount: _frutas.length,
        padding: const EdgeInsets.all(
          8,
        ),
        itemBuilder:
            (
              context,
              index,
            ) {
              final fruta = _frutas[index];
              return _buildFrutaCard(
                fruta,
              );
            },
      ),
    );
  }

  // Card individual para cada fruta
  Widget _buildFrutaCard(
    Fruta fruta,
  ) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(
        vertical: 8,
        horizontal: 4,
      ),
      child: InkWell(
        onTap: () async {
          // Navegar a la pantalla de detalle
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(
              builder:
                  (
                    context,
                  ) => DetalleFrutaScreen(
                    frutaId: fruta.id,
                  ),
            ),
          );

          // Si hubo cambios, recargar la lista
          if (resultado ==
              true) {
            _cargarFrutas();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(
            12,
          ),
          child: Row(
            children: [
              // Imagen de la fruta
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  8,
                ),
                child: Image.network(
                  fruta.imagenURL,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return Container(
                          width: 80,
                          height: 80,
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.image_not_supported,
                          ),
                        );
                      },
                ),
              ),
              const SizedBox(
                width: 16,
              ),
              // Información de la fruta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fruta.nombre,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Text(
                      'Precio: \$${fruta.precio.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    Text(
                      fruta.activo
                          ? 'Estado: Activo'
                          : 'Estado: Inactivo',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 4,
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.inventory_2,
                          size: 16,
                          color:
                              fruta.existencia <
                                  10
                              ? Colors.red
                              : Colors.green,
                        ),
                        const SizedBox(
                          width: 4,
                        ),
                        Text(
                          'Existencia: ${fruta.existencia}',
                          style: TextStyle(
                            fontSize: 14,
                            color:
                                fruta.existencia <
                                    10
                                ? Colors.red
                                : Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Flecha para indicar que es clickeable
              const Icon(
                Icons.chevron_right,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
