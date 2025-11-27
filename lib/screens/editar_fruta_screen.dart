import 'package:flutter/material.dart';
import '../models/fruta.dart';
import '../services/fruta_service.dart';

class EditarFrutaScreen
    extends
        StatefulWidget {
  final Fruta fruta;

  const EditarFrutaScreen({
    Key? key,
    required this.fruta,
  }) : super(
         key: key,
       );

  @override
  State<
    EditarFrutaScreen
  >
  createState() => _EditarFrutaScreenState();
}

class _EditarFrutaScreenState
    extends
        State<
          EditarFrutaScreen
        > {
  final _formKey =
      GlobalKey<
        FormState
      >();
  final _frutaService = FrutaService();

  // Controladores para los campos del formulario
  late TextEditingController _nombreController;
  late TextEditingController _imagenController;
  late TextEditingController _precioController;
  late TextEditingController _existenciaController;
  late TextEditingController _detallesController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Inicializar controladores con los valores actuales de la fruta
    _nombreController = TextEditingController(
      text: widget.fruta.nombre,
    );
    _imagenController = TextEditingController(
      text: widget.fruta.imagenURL,
    );
    _precioController = TextEditingController(
      text: widget.fruta.precio.toString(),
    );
    _existenciaController = TextEditingController(
      text: widget.fruta.existencia.toString(),
    );
    _detallesController = TextEditingController(
      text: widget.fruta.detalles,
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _imagenController.dispose();
    _precioController.dispose();
    _existenciaController.dispose();
    _detallesController.dispose();
    super.dispose();
  }

  // Actualizar la fruta
  Future<
    void
  >
  _actualizarFruta() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(
      () {
        _isLoading = true;
      },
    );

    try {
      // Crear el objeto fruta con los datos actualizados
      final frutaActualizada = Fruta(
        id: widget.fruta.id,
        nombre: _nombreController.text,
        imagenURL: _imagenController.text,
        precio: double.parse(
          _precioController.text,
        ),
        existencia: int.parse(
          _existenciaController.text,
        ),
        detalles: _detallesController.text,
        activo: widget.fruta.activo,
      );

      await _frutaService.actualizarFruta(
        widget.fruta.id,
        frutaActualizada,
      );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          const SnackBar(
            content: Text(
              'Fruta actualizada exitosamente',
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(
          context,
          true,
        ); // true indica que se actualizó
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
          'Editar Fruta',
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
                  labelText: 'URL de imagen',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.image,
                  ),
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
                  labelText: 'Existencia *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.inventory_2,
                  ),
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
                ),
                maxLines: 3,
              ),
              const SizedBox(
                height: 24,
              ),

              // Botón de actualizar
              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : _actualizarFruta,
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
                        'Actualizar fruta',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
              ),
              const SizedBox(
                height: 8,
              ),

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
