class Tamal {
  final int id;
  final String nombre;
  final String descripcion;
  final int masa;
  final int relleno;
  final int envoltura;
  final int picante;
  final double precioUnidad;
  final double precioMediaDocena;
  final double precioDocena;

  Tamal({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.masa,
    required this.relleno,
    required this.envoltura,
    required this.picante,
    required this.precioUnidad,
    required this.precioMediaDocena,
    required this.precioDocena,
  });

  factory Tamal.fromJson(Map<String, dynamic> json) => Tamal(
    id: json['id'],
    nombre: json['nombre'],
    descripcion: json['descripcion'] ?? '',
    masa: json['masa'],
    relleno: json['relleno'],
    envoltura: json['envoltura'],
    picante: json['picante'],
    precioUnidad: (json['precioUnidad'] as num).toDouble(),
    precioMediaDocena: (json['precioMediaDocena'] as num).toDouble(),
    precioDocena: (json['precioDocena'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'nombre': nombre,
    'descripcion': descripcion,
    'masa': masa,
    'relleno': relleno,
    'envoltura': envoltura,
    'picante': picante,
    'precioUnidad': precioUnidad,
    'precioMediaDocena': precioMediaDocena,
    'precioDocena': precioDocena,
  };
}
