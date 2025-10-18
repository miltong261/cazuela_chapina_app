class Usuario {
  final int id;
  final String nombre;
  final String email;
  final String rol;
  final int rolId;
  final String sucursal;
  final int sucursalId;
  final bool activo;

  Usuario({
    required this.id,
    required this.nombre,
    required this.email,
    required this.rol,
    required this.rolId,
    required this.sucursal,
    required this.sucursalId,
    required this.activo,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? '',
      email: json['email'] ?? '',
      rol: json['rol'] ?? '',
      rolId: json['rolId'] ?? 0,
      sucursal: json['sucursal'] ?? '',
      sucursalId: json['sucursalId'] ?? 0,
      activo: json['activo'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'email': email,
      'rol': rol,
      'rolId': rolId,
      'sucursal': sucursal,
      'sucursalId': sucursalId,
      'activo': activo,
    };
  }
}
