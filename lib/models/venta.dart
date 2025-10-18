class Venta {
  final int id;
  final String clienteNombre;
  final String clienteTelefono;
  final String clienteDireccion;
  final DateTime fecha;
  final int tipo;
  final int pago;
  final String usuario;
  final String sucursal;
  final double total;
  final List<VentaTamal> tamales;
  final List<VentaBebida> bebidas;
  final List<VentaCombo> combos;

  Venta({
    required this.id,
    required this.clienteNombre,
    required this.clienteTelefono,
    required this.clienteDireccion,
    required this.fecha,
    required this.tipo,
    required this.pago,
    required this.usuario,
    required this.sucursal,
    required this.total,
    required this.tamales,
    required this.bebidas,
    required this.combos,
  });

  factory Venta.fromJson(Map<String, dynamic> json) => Venta(
    id: json['id'],
    clienteNombre: json['clienteNombre'] ?? '',
    clienteTelefono: json['clienteTelefono'] ?? '',
    clienteDireccion: json['clienteDireccion'] ?? '',
    fecha: DateTime.parse(json['fecha']),
    tipo: json['tipo'],
    pago: json['pago'],
    usuario: json['usuario'],
    sucursal: json['sucursal'],
    total: (json['total'] ?? 0).toDouble(),
    tamales: (json['tamales'] as List? ?? [])
        .map((t) => VentaTamal.fromJson(t))
        .toList(),
    bebidas: (json['bebidas'] as List? ?? [])
        .map((b) => VentaBebida.fromJson(b))
        .toList(),
    combos: (json['combos'] as List? ?? [])
        .map((c) => VentaCombo.fromJson(c))
        .toList(),
  );
}

class VentaTamal {
  final int tamalId;
  final String nombre;
  final int presentacion;
  final int cantidad;
  final double precio;

  VentaTamal({
    required this.tamalId,
    required this.nombre,
    required this.presentacion,
    required this.cantidad,
    required this.precio,
  });

  factory VentaTamal.fromJson(Map<String, dynamic> json) => VentaTamal(
    tamalId: json['tamalId'] ?? 0,
    nombre: json['nombre'] ?? '',
    presentacion: json['presentacion'] ?? 0,
    cantidad: json['cantidad'] ?? 0,
    precio: (json['precio'] ?? 0).toDouble(),
  );
}

class VentaBebida {
  final int bebidaId;
  final String nombre;
  final int presentacion;
  final int cantidad;
  final double precio;

  VentaBebida({
    required this.bebidaId,
    required this.nombre,
    required this.presentacion,
    required this.cantidad,
    required this.precio,
  });

  factory VentaBebida.fromJson(Map<String, dynamic> json) => VentaBebida(
    bebidaId: json['bebidaId'] ?? 0,
    nombre: json['nombre'] ?? '',
    presentacion: json['presentacion'] ?? 0,
    cantidad: json['cantidad'] ?? 0,
    precio: (json['precio'] ?? 0).toDouble(),
  );
}

class VentaCombo {
  final int comboId;
  final String nombre;
  final int cantidad;
  final double precio;
  final ComboDetalles? detalles;

  VentaCombo({
    required this.comboId,
    required this.nombre,
    required this.cantidad,
    required this.precio,
    this.detalles,
  });

  factory VentaCombo.fromJson(Map<String, dynamic> json) => VentaCombo(
    comboId: json['comboId'] ?? 0,
    nombre: json['nombre'] ?? '',
    cantidad: json['cantidad'] ?? 0,
    precio: (json['precio'] ?? 0).toDouble(),
    detalles: json['detalles'] != null
        ? ComboDetalles.fromJson(json['detalles'])
        : null,
  );
}

class ComboDetalles {
  final List<VentaTamal> tamales;
  final List<VentaBebida> bebidas;

  ComboDetalles({required this.tamales, required this.bebidas});

  factory ComboDetalles.fromJson(Map<String, dynamic> json) => ComboDetalles(
    tamales: (json['tamales'] as List? ?? [])
        .map((t) => VentaTamal.fromJson(t))
        .toList(),
    bebidas: (json['bebidas'] as List? ?? [])
        .map((b) => VentaBebida.fromJson(b))
        .toList(),
  );
}
