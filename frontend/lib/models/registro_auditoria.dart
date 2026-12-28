class RegistroAuditoria {
  final int id;
  final String usuario;
  final String rol;
  final String accion;
  final String recurso;
  final String fechaHora;

  const RegistroAuditoria({
    required this.id,
    required this.usuario,
    required this.rol,
    required this.accion,
    required this.recurso,
    required this.fechaHora,
  });

  factory RegistroAuditoria.fromJson(Map<String, dynamic> json) => RegistroAuditoria(
        id: json['id'] as int,
        usuario: json['usuario']?.toString() ?? '',
        rol: json['rol']?.toString() ?? '',
        accion: json['accion']?.toString() ?? '',
        recurso: json['recurso']?.toString() ?? '',
        fechaHora: json['fechaHora']?.toString() ?? '',
      );
}
