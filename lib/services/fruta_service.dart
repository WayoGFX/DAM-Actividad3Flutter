import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/fruta.dart'; // modeloo
// servicio que maneja todas las peticiones HTTP de la api

class FrutaService {
  // http://10.0.2.2:3000
  // http://localhost:3000
  static const String baseUrl = 'http://10.0.2.2:3000/api/frutas';

  // obtener todas las frutas
  Future<
    List<
      Fruta
    >
  >
  obtenerFrutas() async {
    try {
      final response = await http.get(
        Uri.parse(
          baseUrl,
        ),
      );

      if (response.statusCode ==
          200) {
        // decodificar el JSON y convertirlo a lista de Frutas para poder pintarla
        List<
          dynamic
        >
        jsonList = json.decode(
          response.body,
        );
        return jsonList
            .map(
              (
                json,
              ) => Fruta.fromJson(
                json,
              ),
            )
            .toList();
      } else {
        throw Exception(
          'Error al cargar frutas',
        );
      }
    } catch (
      e
    ) {
      throw Exception(
        'Error de conexión: $e',
      );
    }
  }

  // obtener una fruta específica
  Future<
    Fruta
  >
  obtenerFruta(
    int id,
  ) async {
    final response = await http.get(
      Uri.parse(
        '$baseUrl/$id',
      ),
    );

    if (response.statusCode ==
        200) {
      return Fruta.fromJson(
        json.decode(
          response.body,
        ),
      );
    } else {
      throw Exception(
        'Fruta no encontrada',
      );
    }
  }

  // crear una nueva fruta
  Future<
    Fruta
  >
  crearFruta(
    Fruta fruta,
  ) async {
    final response = await http.post(
      Uri.parse(
        baseUrl,
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(
        fruta.toJson(), // se codifica
      ),
    );

    if (response.statusCode ==
        201) {
      return Fruta.fromJson(
        json.decode(
          response.body,
        ),
      );
    } else {
      final error = json.decode(
        response.body,
      );
      throw Exception(
        error['error'] ??
            'Error al crear fruta',
      );
    }
  }

  // actualizar fruta
  Future<
    Fruta
  >
  actualizarFruta(
    int id,
    Fruta fruta,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/$id',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(
        fruta.toJson(),
      ),
    );

    if (response.statusCode ==
        200) {
      return Fruta.fromJson(
        json.decode(
          response.body,
        ),
      );
    } else {
      final error = json.decode(
        response.body,
      );
      throw Exception(
        error['error'] ??
            'Error al actualizar fruta',
      );
    }
  }

  // actualizar existencia | sumar y restarle
  Future<
    Fruta
  >
  actualizarExistencia(
    int id,
    int cantidad,
  ) async {
    final response = await http.patch(
      Uri.parse(
        '$baseUrl/$id/existencia',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: json.encode(
        {
          'cantidad': cantidad,
        },
      ),
    );

    if (response.statusCode ==
        200) {
      return Fruta.fromJson(
        json.decode(
          response.body,
        ),
      );
    } else {
      final error = json.decode(
        response.body,
      );
      throw Exception(
        error['error'] ??
            'Error al actualizar existencia',
      );
    }
  }

  // eliminar una fruta
  Future<
    void
  >
  eliminarFruta(
    int id,
  ) async {
    final response = await http.delete(
      Uri.parse(
        '$baseUrl/$id',
      ),
    );

    if (response.statusCode !=
        200) {
      throw Exception(
        'Error al eliminar fruta',
      );
    }
  }
}
