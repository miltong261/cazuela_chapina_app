class ComboExtra {
  String nombre;
  int cantidad;

  ComboExtra({required this.nombre, required this.cantidad});

  factory ComboExtra.fromJson(Map<String, dynamic> json) {
    return ComboExtra(
      nombre: json['nombre'] ?? '',
      cantidad: json['cantidad'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'nombre': nombre, 'cantidad': cantidad};
  }
}

class ComboTamal {
  int tamalId;
  String nombre;
  int cantidad;
  int presentacion;

  ComboTamal({
    required this.tamalId,
    required this.nombre,
    required this.cantidad,
    required this.presentacion,
  });

  factory ComboTamal.fromJson(Map<String, dynamic> json) {
    return ComboTamal(
      tamalId: json['tamalId'],
      nombre: json['nombre'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      presentacion: json['presentacion'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tamalId': tamalId,
      'nombre': nombre,
      'cantidad': cantidad,
      'presentacion': presentacion,
    };
  }
}

class ComboBebida {
  int bebidaId;
  String nombre;
  int cantidad;
  int presentacion;

  ComboBebida({
    required this.bebidaId,
    required this.nombre,
    required this.cantidad,
    required this.presentacion,
  });

  factory ComboBebida.fromJson(Map<String, dynamic> json) {
    return ComboBebida(
      bebidaId: json['bebidaId'],
      nombre: json['nombre'] ?? '',
      cantidad: json['cantidad'] ?? 0,
      presentacion: json['presentacion'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bebidaId': bebidaId,
      'nombre': nombre,
      'cantidad': cantidad,
      'presentacion': presentacion,
    };
  }
}

class Combo {
  int id;
  String nombre;
  String descripcion;
  bool esEstacional;
  String descripcionEstacional;
  List<ComboTamal> tamales;
  List<ComboBebida> bebidas;
  List<ComboExtra> extras;
  double precio;

  Combo({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.esEstacional,
    required this.descripcionEstacional,
    required this.tamales,
    required this.bebidas,
    required this.extras,
    required this.precio,
  });

  factory Combo.fromJson(Map<String, dynamic> json) {
    return Combo(
      id: json['id'],
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      esEstacional: json['esEstacional'] ?? false,
      descripcionEstacional: json['descripcionEstacional'] ?? '',
      tamales: (json['tamales'] as List<dynamic>? ?? [])
          .map((e) => ComboTamal.fromJson(e))
          .toList(),
      bebidas: (json['bebidas'] as List<dynamic>? ?? [])
          .map((e) => ComboBebida.fromJson(e))
          .toList(),
      extras: (json['extras'] as List<dynamic>? ?? [])
          .map((e) => ComboExtra.fromJson(e))
          .toList(),
      precio: (json['precio'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'esEstacional': esEstacional,
      'descripcionEstacional': descripcionEstacional,
      'tamales': tamales.map((e) => e.toJson()).toList(),
      'bebidas': bebidas.map((e) => e.toJson()).toList(),
      'extras': extras.map((e) => e.toJson()).toList(),
      'precio': precio,
    };
  }
}
