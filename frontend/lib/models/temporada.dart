class TemporadaItem {
  final int id;
  final String nombre;
  final String fechaInicio;
  final String fechaFin;
  final int grupos;
  final int colonos;
  final int docentes;
  final int coordinadores;
  final int recorridos;

  const TemporadaItem({
    required this.id,
    required this.nombre,
    required this.fechaInicio,
    required this.fechaFin,
    required this.grupos,
    required this.colonos,
    required this.docentes,
    required this.coordinadores,
    required this.recorridos,
  });

  factory TemporadaItem.fromJson(Map<String, dynamic> json) {
    return TemporadaItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      fechaInicio: json['fechaInicio']?.toString() ?? '',
      fechaFin: json['fechaFin']?.toString() ?? '',
      grupos: (json['grupos'] as num?)?.toInt() ?? 0,
      colonos: (json['colonos'] as num?)?.toInt() ?? 0,
      docentes: (json['docentes'] as num?)?.toInt() ?? 0,
      coordinadores: (json['coordinadores'] as num?)?.toInt() ?? 0,
      recorridos: (json['recorridos'] as num?)?.toInt() ?? 0,
    );
  }
}

class ColonoAsignado {
  final int asignacionId;
  final String dni;
  final String nombre;
  final String apellido;
  final String fechaNacimiento;
  final int edad;
  final String? desde;
  final String? hasta;

  const ColonoAsignado({
    required this.asignacionId,
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.fechaNacimiento,
    required this.edad,
    this.desde,
    this.hasta,
  });

  factory ColonoAsignado.fromJson(Map<String, dynamic> json) {
    return ColonoAsignado(
      asignacionId: (json['asignacionId'] as num?)?.toInt() ?? 0,
      dni: json['dni']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      apellido: json['apellido']?.toString() ?? '',
      fechaNacimiento: json['fechaNacimiento']?.toString() ?? '',
      edad: (json['edad'] as num?)?.toInt() ?? 0,
      desde: json['desde']?.toString(),
      hasta: json['hasta']?.toString(),
    );
  }

  String get nombreCompleto => '$apellido, $nombre';
}

class DocenteAsignado {
  final int asignacionId;
  final int idPersonal;
  final String dni;
  final String nombre;
  final String apellido;
  final String? desde;
  final String? hasta;

  const DocenteAsignado({
    required this.asignacionId,
    required this.idPersonal,
    required this.dni,
    required this.nombre,
    required this.apellido,
    this.desde,
    this.hasta,
  });

  factory DocenteAsignado.fromJson(Map<String, dynamic> json) {
    return DocenteAsignado(
      asignacionId: (json['asignacionId'] as num?)?.toInt() ?? 0,
      idPersonal: (json['idPersonal'] as num?)?.toInt() ?? 0,
      dni: json['dni']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      apellido: json['apellido']?.toString() ?? '',
      desde: json['desde']?.toString(),
      hasta: json['hasta']?.toString(),
    );
  }

  String get nombreCompleto => '$apellido, $nombre';
}

class ActividadGrupo {
  final int id;
  final String fecha;
  final String descripcion;
  final String observaciones;
  final int? idPersonal;
  final String profesor;

  const ActividadGrupo({
    required this.id,
    required this.fecha,
    required this.descripcion,
    required this.observaciones,
    required this.idPersonal,
    required this.profesor,
  });

  factory ActividadGrupo.fromJson(Map<String, dynamic> json) {
    return ActividadGrupo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      fecha: json['fecha']?.toString() ?? '',
      descripcion: json['descripcion']?.toString() ?? '',
      observaciones: json['observaciones']?.toString() ?? '',
      idPersonal: (json['idPersonal'] as num?)?.toInt(),
      profesor: json['profesor']?.toString() ?? '',
    );
  }
}

class MediaGrupo {
  final int id;
  final String tipo;
  final String url;
  final String titulo;
  final String? fechaSubida;

  const MediaGrupo({
    required this.id,
    required this.tipo,
    required this.url,
    required this.titulo,
    this.fechaSubida,
  });

  factory MediaGrupo.fromJson(Map<String, dynamic> json) {
    return MediaGrupo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      tipo: json['tipo']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      titulo: json['titulo']?.toString() ?? '',
      fechaSubida: json['fechaSubida']?.toString(),
    );
  }
}

class GrupoEtario {
  final int id;
  final String nombre;
  final int? edadMinima;
  final int? edadMaxima;
  final List<ColonoAsignado> colonos;
  final List<DocenteAsignado> docentes;
  final List<ActividadGrupo> actividades;
  final List<MediaGrupo> media;

  const GrupoEtario({
    required this.id,
    required this.nombre,
    required this.edadMinima,
    required this.edadMaxima,
    required this.colonos,
    required this.docentes,
    required this.actividades,
    required this.media,
  });

  factory GrupoEtario.fromJson(Map<String, dynamic> json) {
    List<T> mapear<T>(Object? crudo, T Function(Map<String, dynamic>) fromJson) {
      final lista = <T>[];
      if (crudo is List) {
        for (final item in crudo) {
          if (item is Map<String, dynamic>) lista.add(fromJson(item));
        }
      }
      return lista;
    }

    return GrupoEtario(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      edadMinima: (json['edadMinima'] as num?)?.toInt(),
      edadMaxima: (json['edadMaxima'] as num?)?.toInt(),
      colonos: mapear(json['colonos'], ColonoAsignado.fromJson),
      docentes: mapear(json['docentes'], DocenteAsignado.fromJson),
      actividades: mapear(json['actividades'], ActividadGrupo.fromJson),
      media: mapear(json['media'], MediaGrupo.fromJson),
    );
  }

  String get rango {
    final min = edadMinima?.toString() ?? '?';
    final max = edadMaxima?.toString() ?? '?';
    return '$min a $max años';
  }
}

class RecorridoTemporada {
  final int id;
  final int? numero;
  final String descripcion;
  final String estado;
  final String zona;
  final int dias;
  final int vehiculos;
  final int choferes;
  final int coordinadores;
  final int pasajeros;

  const RecorridoTemporada({
    required this.id,
    required this.numero,
    required this.descripcion,
    required this.estado,
    required this.zona,
    required this.dias,
    required this.vehiculos,
    required this.choferes,
    required this.coordinadores,
    required this.pasajeros,
  });

  factory RecorridoTemporada.fromJson(Map<String, dynamic> json) {
    return RecorridoTemporada(
      id: (json['id'] as num?)?.toInt() ?? 0,
      numero: (json['numero'] as num?)?.toInt(),
      descripcion: json['descripcion']?.toString() ?? '',
      estado: json['estado']?.toString() ?? '',
      zona: json['zona']?.toString() ?? '',
      dias: (json['dias'] as num?)?.toInt() ?? 0,
      vehiculos: (json['vehiculos'] as num?)?.toInt() ?? 0,
      choferes: (json['choferes'] as num?)?.toInt() ?? 0,
      coordinadores: (json['coordinadores'] as num?)?.toInt() ?? 0,
      pasajeros: (json['pasajeros'] as num?)?.toInt() ?? 0,
    );
  }

  String get etiqueta => numero == null ? 'Recorrido $id' : 'Recorrido $numero';
}

class PersonaSimple {
  final int id;
  final String dni;
  final String nombre;
  final String apellido;
  final String estado;
  final String nombreCompleto;

  const PersonaSimple({
    required this.id,
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.estado,
    required this.nombreCompleto,
  });

  factory PersonaSimple.fromJson(Map<String, dynamic> json) {
    final nombre = json['nombre']?.toString() ?? '';
    final apellido = json['apellido']?.toString() ?? '';
    return PersonaSimple(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dni: json['dni']?.toString() ?? '',
      nombre: nombre,
      apellido: apellido,
      estado: json['estado']?.toString() ?? '',
      nombreCompleto: json['nombreCompleto']?.toString() ?? '$apellido, $nombre',
    );
  }
}

class ColonoDisponible {
  final String dni;
  final String nombre;
  final String apellido;
  final String fechaNacimiento;
  final int edad;
  final String nombreCompleto;

  const ColonoDisponible({
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.fechaNacimiento,
    required this.edad,
    required this.nombreCompleto,
  });

  factory ColonoDisponible.fromJson(Map<String, dynamic> json) {
    final nombre = json['nombre']?.toString() ?? '';
    final apellido = json['apellido']?.toString() ?? '';
    return ColonoDisponible(
      dni: json['dni']?.toString() ?? '',
      nombre: nombre,
      apellido: apellido,
      fechaNacimiento: json['fechaNacimiento']?.toString() ?? '',
      edad: (json['edad'] as num?)?.toInt() ?? 0,
      nombreCompleto: json['nombreCompleto']?.toString() ?? '$apellido, $nombre',
    );
  }
}

class TemporadaDetalle {
  final int id;
  final String nombre;
  final String fechaInicio;
  final String fechaFin;
  final List<GrupoEtario> grupos;
  final List<RecorridoTemporada> recorridos;
  final List<DocenteAsignado> coordinadoresAsignados;
  final List<PersonaSimple> profesores;
  final List<PersonaSimple> coordinadoresDisponibles;
  final List<ColonoDisponible> colonosDisponibles;
  final int totalColonos;
  final int totalDocentes;
  final int totalCoordinadores;

  const TemporadaDetalle({
    required this.id,
    required this.nombre,
    required this.fechaInicio,
    required this.fechaFin,
    required this.grupos,
    required this.recorridos,
    required this.coordinadoresAsignados,
    required this.profesores,
    required this.coordinadoresDisponibles,
    required this.colonosDisponibles,
    required this.totalColonos,
    required this.totalDocentes,
    required this.totalCoordinadores,
  });

  factory TemporadaDetalle.fromJson(Map<String, dynamic> json) {
    List<T> mapear<T>(Object? crudo, T Function(Map<String, dynamic>) fromJson) {
      final lista = <T>[];
      if (crudo is List) {
        for (final item in crudo) {
          if (item is Map<String, dynamic>) lista.add(fromJson(item));
        }
      }
      return lista;
    }

    return TemporadaDetalle(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      fechaInicio: json['fechaInicio']?.toString() ?? '',
      fechaFin: json['fechaFin']?.toString() ?? '',
      grupos: mapear(json['grupos'], GrupoEtario.fromJson),
      recorridos: mapear(json['recorridos'], RecorridoTemporada.fromJson),
      coordinadoresAsignados: mapear(json['coordinadoresAsignados'], DocenteAsignado.fromJson),
      profesores: mapear(json['profesores'], PersonaSimple.fromJson),
      coordinadoresDisponibles: mapear(json['coordinadoresDisponibles'], PersonaSimple.fromJson),
      colonosDisponibles: mapear(json['colonosDisponibles'], ColonoDisponible.fromJson),
      totalColonos: (json['totalColonos'] as num?)?.toInt() ?? 0,
      totalDocentes: (json['totalDocentes'] as num?)?.toInt() ?? 0,
      totalCoordinadores: (json['totalCoordinadores'] as num?)?.toInt() ?? 0,
    );
  }
}

class ResultadoAsignacion {
  final int asignados;
  final int sinGrupo;
  final TemporadaDetalle temporada;

  const ResultadoAsignacion({
    required this.asignados,
    required this.sinGrupo,
    required this.temporada,
  });

  factory ResultadoAsignacion.fromJson(Map<String, dynamic> json) {
    return ResultadoAsignacion(
      asignados: (json['asignados'] as num?)?.toInt() ?? 0,
      sinGrupo: (json['sinGrupo'] as num?)?.toInt() ?? 0,
      temporada: TemporadaDetalle.fromJson(
        (json['temporada'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
    );
  }
}
