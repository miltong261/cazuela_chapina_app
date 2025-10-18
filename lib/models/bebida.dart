class Bebida {
  final int id;
  final String nombre;
  final String descripcion;
  final int tipo;
  final int endulzante;
  final List<int> toppings;
  final double precioVaso;
  final double precioJarro;

  Bebida({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.tipo,
    required this.endulzante,
    required this.toppings,
    required this.precioVaso,
    required this.precioJarro,
  });

  factory Bebida.fromJson(Map<String, dynamic> json) => Bebida(
    id: json['id'],
    nombre: json['nombre'],
    descripcion: json['descripcion'] ?? '',
    tipo: json['tipo'],
    endulzante: json['endulzante'],
    toppings: List<int>.from(json['toppings'] ?? []),
    precioVaso: (json['precioVaso'] as num).toDouble(),
    precioJarro: (json['precioJarro'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'tipo': tipo,
    'endulzante': endulzante,
    'toppings': toppings,
    'precioVaso': precioVaso,
    'precioJarro': precioJarro,
  };
}
