import 'package:flutter/material.dart';
import '../models/fruta.dart';
import '../services/fruta_service.dart';

class AgregarFrutaScreen
    extends
        StatefulWidget {
  const AgregarFrutaScreen({
    Key? key,
  }) : super(
         key: key,
       );

  @override
  State<
    AgregarFrutaScreen
  >
  createState() => _AgregarFrutaScreenState();
}

class _AgregarFrutaScreenState
    extends
        State<
          AgregarFrutaScreen
        > {
  final _formKey =
      GlobalKey<
        FormState
      >();
  final _frutaService = FrutaService();

  // Controladores para los campos del formulario
  final _nombreController = TextEditingController();
  final _imagenController = TextEditingController();
  final _precioController = TextEditingController();
  final _existenciaController = TextEditingController();
  final _detallesController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    // Liberar los controladores cuando ya no se necesiten
    _nombreController.dispose();
    _imagenController.dispose();
    _precioController.dispose();
    _existenciaController.dispose();
    _detallesController.dispose();
    super.dispose();
  }

  // Guardar la fruta
  Future<
    void
  >
  _guardarFruta() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(
      () {
        _isLoading = true;
      },
    );

    try {
      // Crear el objeto fruta con los datos del formulario
      final nuevaFruta = Fruta(
        id: 0, // El ID lo asigna el servidor
        nombre: _nombreController.text,
        imagenURL: _imagenController.text.isEmpty
            ? 'https://via.placeholder.com/400'
            : _imagenController.text,
        precio: double.parse(
          _precioController.text,
        ),
        existencia: int.parse(
          _existenciaController.text,
        ),
        detalles: _detallesController.text,
        activo: true,
      );

      await _frutaService.crearFruta(
        nuevaFruta,
      );

      // Mostrar mensaje de éxito y volver a la pantalla anterior
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(
            content: Text(
              'Fruta agregada exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(
          context,
          true,
        ); // true indica que se agregó una fruta
      }
    } catch (
      e
    ) {
      setState(
        () {
          _isLoading = false;
        },
      );

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            'Error: $e',
          ),
          backgroundColor: Colors.red,
        ),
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
          'Agregar Fruta',
        ),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(
          16,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Campo: Nombre
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.food_bank,
                  ),
                ),
                validator:
                    (
                      value,
                    ) {
                      if (value ==
                              null ||
                          value.isEmpty) {
                        return 'Por favor ingresa el nombre';
                      }
                      return null;
                    },
              ),
              const SizedBox(
                height: 16,
              ),

              // Campo: URL de imagen
              TextFormField(
                controller: _imagenController,
                decoration: const InputDecoration(
                  labelText: 'URL de imagen - Pixabay o Unshplash por compatibilidad',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.image,
                  ),
                  hintText: 'Opcional',
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(
                height: 16,
              ),

              // Campo: Precio
              TextFormField(
                controller: _precioController,
                decoration: const InputDecoration(
                  labelText: 'Precio *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.attach_money,
                  ),
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator:
                    (
                      value,
                    ) {
                      if (value ==
                              null ||
                          value.isEmpty) {
                        return 'Por favor ingresa el precio';
                      }
                      final precio = double.tryParse(
                        value,
                      );
                      if (precio ==
                              null ||
                          precio <
                              0) {
                        return 'Ingresa un precio válido';
                      }
                      return null;
                    },
              ),
              const SizedBox(
                height: 16,
              ),

              // Campo: Existencia
              TextFormField(
                controller: _existenciaController,
                decoration: const InputDecoration(
                  labelText: 'Existencia inicial *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.inventory_2,
                  ),
                  hintText: '0',
                ),
                keyboardType: TextInputType.number,
                validator:
                    (
                      value,
                    ) {
                      if (value ==
                              null ||
                          value.isEmpty) {
                        return 'Por favor ingresa la existencia';
                      }
                      final existencia = int.tryParse(
                        value,
                      );
                      if (existencia ==
                              null ||
                          existencia <
                              0) {
                        return 'La existencia no puede ser negativa';
                      }
                      return null;
                    },
              ),
              const SizedBox(
                height: 16,
              ),

              // Campo: Detalles
              TextFormField(
                controller: _detallesController,
                decoration: const InputDecoration(
                  labelText: 'Detalles',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.description,
                  ),
                  hintText: 'Descripción de la fruta',
                ),
                maxLines: 3,
              ),
              const SizedBox(
                height: 24,
              ),

              // Botón de guardar
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : _guardarFruta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.all(
                    16,
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Guardar fruta',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
              ),
              const SizedBox(
                height: 8,
              ),

              // Nota sobre campos obligatorios
              Text(
                '* Campos obligatorios',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
