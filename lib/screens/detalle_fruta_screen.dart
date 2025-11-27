import 'package:flutter/material.dart';
import '../models/fruta.dart';
import '../services/fruta_service.dart';
import 'editar_fruta_screen.dart';

class DetalleFrutaScreen
    extends
        StatefulWidget {
  final int frutaId;

  const DetalleFrutaScreen({
    Key? key,
    required this.frutaId,
  }) : super(
         key: key,
       );

  @override
  State<
    DetalleFrutaScreen
  >
  createState() => _DetalleFrutaScreenState();
}

class _DetalleFrutaScreenState
    extends
        State<
          DetalleFrutaScreen
        > {
  final FrutaService _frutaService = FrutaService();
  Fruta? _fruta;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarFruta();
  }

  // Cargar los datos de la fruta
  Future<
    void
  >
  _cargarFruta() async {
    setState(
      () {
        _isLoading = true;
        _error = null;
      },
    );

    try {
      final fruta = await _frutaService.obtenerFruta(
        widget.frutaId,
      );
      setState(
        () {
          _fruta = fruta;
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

  // Agregar unidades a la existencia
  Future<
    void
  >
  _agregarUnidades(
    int cantidad,
  ) async {
    try {
      final frutaActualizada = await _frutaService.actualizarExistencia(
        widget.frutaId,
        cantidad,
      );

      setState(
        () {
          _fruta = frutaActualizada;
        },
      );

      _mostrarMensaje(
        'Se agregaron $cantidad unidades',
      );
    } catch (
      e
    ) {
      _mostrarMensaje(
        'Error: $e',
        esError: true,
      );
    }
  }

  // Quitar unidades de la existencia
  Future<
    void
  >
  _quitarUnidades(
    int cantidad,
  ) async {
    try {
      final frutaActualizada = await _frutaService.actualizarExistencia(
        widget.frutaId,
        -cantidad, // Cantidad negativa para restar
      );

      setState(
        () {
          _fruta = frutaActualizada;
        },
      );

      _mostrarMensaje(
        'Se quitaron $cantidad unidades',
      );
    } catch (
      e
    ) {
      _mostrarMensaje(
        'Error: $e',
        esError: true,
      );
    }
  }

  // Mostrar un snackbar con un mensaje
  void _mostrarMensaje(
    String mensaje, {
    bool esError = false,
  }) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
        ),
        backgroundColor: esError
            ? Colors.red
            : Colors.green,
        duration: const Duration(
          seconds: 2,
        ),
      ),
    );
  }

  // Mostrar diálogo para ingresar cantidad
  Future<
    void
  >
  _mostrarDialogoCantidad({
    required bool esAgregar,
  }) async {
    final controller = TextEditingController();

    final resultado =
        await showDialog<
          int
        >(
          context: context,
          builder:
              (
                context,
              ) => AlertDialog(
                title: Text(
                  esAgregar
                      ? 'Agregar unidades'
                      : 'Eliminar unidades',
                ),
                content: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad',
                    border: OutlineInputBorder(),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(
                      context,
                    ),
                    child: const Text(
                      'Cancelar',
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final cantidad = int.tryParse(
                        controller.text,
                      );
                      if (cantidad !=
                              null &&
                          cantidad >
                              0) {
                        Navigator.pop(
                          context,
                          cantidad,
                        );
                      }
                    },
                    child: const Text(
                      'Confirmar',
                    ),
                  ),
                ],
              ),
        );

    if (resultado !=
        null) {
      if (esAgregar) {
        await _agregarUnidades(
          resultado,
        );
      } else {
        await _quitarUnidades(
          resultado,
        );
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detalle de Fruta',
        ),
        backgroundColor: Colors.green,
        actions: [
          // Botón de editar
          IconButton(
            icon: const Icon(
              Icons.edit,
            ),
            onPressed: () async {
              if (_fruta !=
                  null) {
                final resultado = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (
                          context,
                        ) => EditarFrutaScreen(
                          fruta: _fruta!,
                        ),
                  ),
                );

                // Si se editó, recargar los datos
                if (resultado ==
                    true) {
                  _cargarFruta();
                }
              }
            },
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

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
              onPressed: _cargarFruta,
              child: const Text(
                'Reintentar',
              ),
            ),
          ],
        ),
      );
    }

    if (_fruta ==
        null) {
      return const Center(
        child: Text(
          'Fruta no encontrada',
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Imagen grande de la fruta
          Image.network(
            _fruta!.imagenURL,
            height: 300,
            fit: BoxFit.cover,
            errorBuilder:
                (
                  context,
                  error,
                  stackTrace,
                ) {
                  return Container(
                    height: 300,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image_not_supported,
                      size: 80,
                    ),
                  );
                },
          ),

          Padding(
            padding: const EdgeInsets.all(
              16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nombre
                Text(
                  _fruta!.nombre,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(
                  height: 16,
                ),

                // Detalles
                Text(
                  _fruta!.detalles,
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(
                  height: 24,
                ),

                Text(
                  _fruta!.activo
                      ? 'Estado: Activo'
                      : 'Estado: Inactivo',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(
                  height: 24,
                ),
                // Card con información
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(
                      16,
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(
                          icon: Icons.attach_money,
                          label: 'Precio',
                          value: '\$${_fruta!.precio.toStringAsFixed(2)}',
                          color: Colors.green,
                        ),
                        const Divider(
                          height: 24,
                        ),
                        _buildInfoRow(
                          icon: Icons.inventory_2,
                          label: 'Existencia',
                          value: '${_fruta!.existencia} unidades',
                          color:
                              _fruta!.existencia <
                                  10
                              ? Colors.red
                              : Colors.blue,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 24,
                ),

                // Botones para agregar/quitar
                const Text(
                  'Gestionar inventario',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(
                  height: 16,
                ),

                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _mostrarDialogoCantidad(
                          esAgregar: true,
                        ),
                        icon: const Icon(
                          Icons.add,
                        ),
                        label: const Text(
                          'Agregar',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.all(
                            16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 16,
                    ),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _mostrarDialogoCantidad(
                          esAgregar: false,
                        ),
                        icon: const Icon(
                          Icons.remove,
                        ),
                        label: const Text(
                          'Quitar',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.all(
                            16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget para mostrar una fila de información
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: color,
          size: 32,
        ),
        const SizedBox(
          width: 16,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(
              height: 4,
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
