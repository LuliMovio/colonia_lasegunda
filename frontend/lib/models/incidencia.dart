class Seguimiento {
  final String texto;
  final String? estadoNuevo;
  final String autor;
  final String creadoEn;

  const Seguimiento({
    required this.texto,
    required this.estadoNuevo,
    required this.autor,
    required this.creadoEn,
  });

  factory Seguimiento.fromJson(Map<String, dynamic> json) => Seguimiento(
        texto: json['texto']?.toString() ?? '',
        estadoNuevo: json['estadoNuevo']?.toString(),
        autor: json['autor']?.toString() ?? '',
        creadoEn: json['creadoEn']?.toString() ?? '',
      );
}

class Incidencia {
  static const categorias = {
    'transporte': 'Transporte',
    'asistencia': 'Asistencia',
    'retiros': 'Retiros',
    'salud': 'Salud y bienestar',
    'objetos': 'Objetos olvidados',
    'general': 'General',
  };

  static const estados = {
    'abierta': 'Abierta',
    'en_seguimiento': 'En seguimiento',
    'cerrada': 'Cerrada',
  };

  final int id;
  final bool esIncidencia;
  final String categoria;
  final String descripcion;
  final String estado;
  final String comunicadoA;
  final String ocurridaEn;
  final String autor;
  final String? colono;
  final String? grupo;
  final String? recorrido;
  final List<Seguimiento> seguimiento;

  const Incidencia({
    required this.id,
    required this.esIncidencia,
    required this.categoria,
    required this.descripcion,
    required this.estado,
    required this.comunicadoA,
    required this.ocurridaEn,
    required this.autor,
    this.colono,
    this.grupo,
    this.recorrido,
    this.seguimiento = const [],
  });

  String get nombreClase => esIncidencia ? 'Incidencia' : 'Novedad';
  String get nombreCategoria => categorias[categoria] ?? categoria;
  String get nombreEstado => estados[estado] ?? estado;

  /// A quién o a qué corresponde: "Pérez, Juan · 6 y 7".
  String get referencia => [
        if (colono != null) colono!,
        if (grupo != null) grupo!,
        if (recorrido != null) 'Recorrido $recorrido',
      ].join(' · ');

  factory Incidencia.fromJson(Map<String, dynamic> json) => Incidencia(
        id: json['id'] as int,
        esIncidencia: json['clase'] == 'incidencia',
        categoria: json['categoria']?.toString() ?? '',
        descripcion: json['descripcion']?.toString() ?? '',
        estado: json['estado']?.toString() ?? '',
        comunicadoA: json['comunicadoA']?.toString() ?? '',
        ocurridaEn: json['ocurridaEn']?.toString() ?? '',
        autor: json['autor']?.toString() ?? '',
        colono: json['colono']?.toString(),
        grupo: json['grupo']?.toString(),
        recorrido: json['recorrido']?.toString(),
        seguimiento: (json['seguimiento'] as List<dynamic>? ?? [])
            .map((e) => Seguimiento.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
