class Usuario {
  final int? id;
  final String nombre;
  final String apellido;
  final String dni;
  final String email;
  final String? telefono;
  final String rol;
  final bool activo;
  final String? fechaNacimiento;
  final String? direccion;
  final String? datosInteres;

  const Usuario({
    this.id,
    required this.nombre,
    required this.apellido,
    required this.dni,
    required this.email,
    this.telefono,
    required this.rol,
    this.activo = true,
    this.fechaNacimiento,
    this.direccion,
    this.datosInteres,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      nombre: json['nombre']?.toString() ?? '',
      apellido: json['apellido']?.toString() ?? '',
      dni: json['dni']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      telefono: json['telefono']?.toString(),
      rol: json['rol']?.toString() ?? '',
      activo: json['activo'] == true || json['activo'] == 1,
      fechaNacimiento: json['fechaNacimiento']?.toString(),
      direccion: json['direccion']?.toString(),
      datosInteres: json['datosInteres']?.toString(),
    );
  }

  Map<String, dynamic> toJson({String? password}) {
    final data = <String, dynamic>{
      'nombre': nombre,
      'apellido': apellido,
      'dni': dni,
      'email': email,
      'telefono': telefono,
      'rol': rol,
      'activo': activo,
      if (rol == 'colono') ...{
        'fechaNacimiento': fechaNacimiento,
        'direccion': direccion,
        'datosInteres': datosInteres,
      },
    };
    if (password != null && password.isNotEmpty) {
      data['password'] = password;
    }
    return data;
  }
}
