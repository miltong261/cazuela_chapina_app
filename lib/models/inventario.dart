class Inventario {
  final int id;
  final String nombre;
  final int categoria;
  final int unidad;
  final double stockActual;
  final double costoPromedio;
  final String sucursal;
  final int sucursalId;

  Inventario({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.unidad,
    required this.stockActual,
    required this.costoPromedio,
    required this.sucursal,
    required this.sucursalId,
  });

  factory Inventario.fromJson(Map<String, dynamic> json) {
    return Inventario(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      categoria: json['categoria'] ?? 0,
      unidad: json['unidad'] ?? 0,
      stockActual: (json['stockActual'] ?? 0).toDouble(),
      costoPromedio: (json['costoPromedio'] ?? 0).toDouble(),
      sucursal: json['sucursal'] ?? '',
      sucursalId: json['sucursalId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'categoria': categoria,
    'unidad': unidad,
    'stockActual': stockActual,
    'costoPromedio': costoPromedio,
    'sucursalId': sucursalId,
  };
}

class MovimientoInventario {
  final int id;
  final int tipo;
  final double cantidad;
  final String observacion;
  final String usuario;
  final DateTime fecha;

  MovimientoInventario({
    required this.id,
    required this.tipo,
    required this.cantidad,
    required this.observacion,
    required this.usuario,
    required this.fecha,
  });

  factory MovimientoInventario.fromJson(Map<String, dynamic> json) {
    return MovimientoInventario(
      id: json['id'] ?? 0,
      tipo: json['tipo'] ?? 0,
      cantidad: (json['cantidad'] ?? 0).toDouble(),
      observacion: json['observacion'] ?? '',
      usuario: json['usuario'] ?? '',
      fecha: DateTime.parse(json['fecha'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
    'tipo': tipo,
    'cantidad': cantidad,
    'observacion': observacion,
  };
}
