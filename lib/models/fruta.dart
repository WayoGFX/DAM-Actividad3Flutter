// modelo de fruta - quicktype
// sirve para mapear los datos de la api
class Fruta {
  final int id;
  final String nombre;
  final String imagenURL;
  final double precio;
  final int existencia;
  final String detalles;
  final bool activo;

  Fruta({
    required this.id,
    required this.nombre,
    required this.imagenURL,
    required this.precio,
    required this.existencia,
    required this.detalles,
    required this.activo,
  });

  // convertir JSON de la API a objeto
  factory Fruta.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return Fruta(
      id: json['id'],
      nombre: json['nombre'],
      imagenURL: json['imagenURL'],
      precio:
          (json['precio']
                  as num)
              .toDouble(),
      existencia: json['existencia'],
      detalles:
          json['detalles'] ??
          '',
      activo:
          json['activo'] ??
          true,
    );
  }

  Map<
    String,
    dynamic
  >
  toJson() {
    return {
      'nombre': nombre,
      'imagenURL': imagenURL,
      'precio': precio,
      'existencia': existencia,
      'detalles': detalles,
      'activo': activo,
    };
  }
}
