class ConteoRol {
  final String rol;
  final int cantidad;

  const ConteoRol({required this.rol, required this.cantidad});

  factory ConteoRol.fromJson(Map<String, dynamic> json) {
    return ConteoRol(
      rol: json['rol']?.toString() ?? '',
      cantidad: (json['cantidad'] as num?)?.toInt() ?? 0,
    );
  }
}

class AsistenciaResumen {
  final String? fecha;
  final int total;
  final Map<String, int> porEstado;

  const AsistenciaResumen({
    this.fecha,
    required this.total,
    required this.porEstado,
  });

  factory AsistenciaResumen.fromJson(Map<String, dynamic> json) {
    final estados = <String, int>{};
    final crudo = json['porEstado'];
    if (crudo is Map) {
      crudo.forEach((key, value) {
        estados[key.toString()] = (value as num?)?.toInt() ?? 0;
      });
    }
    return AsistenciaResumen(
      fecha: json['fecha']?.toString(),
      total: (json['total'] as num?)?.toInt() ?? 0,
      porEstado: estados,
    );
  }
}

class TemporadaResumen {
  final int? id;
  final String? nombre;
  final String? fechaInicio;
  final String? fechaFin;

  const TemporadaResumen({
    this.id,
    this.nombre,
    this.fechaInicio,
    this.fechaFin,
  });

  factory TemporadaResumen.fromJson(Map<String, dynamic> json) {
    return TemporadaResumen(
      id: (json['id'] as num?)?.toInt(),
      nombre: json['nombre']?.toString(),
      fechaInicio: json['fechaInicio']?.toString(),
      fechaFin: json['fechaFin']?.toString(),
    );
  }
}

class Estadisticas {
  final String? generadoEn;
  final TemporadaResumen? temporada;
  final Map<String, int> resumen;
  final List<ConteoRol> personalPorRol;
  final AsistenciaResumen asistenciaHoy;
  final AsistenciaResumen asistenciaPersonalHoy;
  final Map<String, int> transporteHoy;
  final int alertasPendientes;
  final int solicitudesPendientes;
  final int reemplazosHoy;
  final int actividadesHoy;

  const Estadisticas({
    this.generadoEn,
    this.temporada,
    required this.resumen,
    required this.personalPorRol,
    required this.asistenciaHoy,
    required this.asistenciaPersonalHoy,
    required this.transporteHoy,
    required this.alertasPendientes,
    required this.solicitudesPendientes,
    required this.reemplazosHoy,
    required this.actividadesHoy,
  });

  factory Estadisticas.fromJson(Map<String, dynamic> json) {
    final resumen = <String, int>{};
    final crudo = json['resumen'];
    if (crudo is Map) {
      crudo.forEach((key, value) {
        resumen[key.toString()] = (value as num?)?.toInt() ?? 0;
      });
    }

    final transporte = <String, int>{};
    final crudoTransporte = json['transporteHoy'];
    if (crudoTransporte is Map) {
      crudoTransporte.forEach((key, value) {
        transporte[key.toString()] = (value as num?)?.toInt() ?? 0;
      });
    }

    final roles = <ConteoRol>[];
    final crudoRoles = json['personalPorRol'];
    if (crudoRoles is List) {
      for (final item in crudoRoles) {
        if (item is Map<String, dynamic>) {
          roles.add(ConteoRol.fromJson(item));
        }
      }
    }

    final temporadaCruda = json['temporada'];

    return Estadisticas(
      generadoEn: json['generadoEn']?.toString(),
      temporada: temporadaCruda is Map<String, dynamic>
          ? TemporadaResumen.fromJson(temporadaCruda)
          : null,
      resumen: resumen,
      personalPorRol: roles,
      asistenciaHoy: AsistenciaResumen.fromJson(
        (json['asistenciaHoy'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      asistenciaPersonalHoy: AsistenciaResumen.fromJson(
        (json['asistenciaPersonalHoy'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      transporteHoy: transporte,
      alertasPendientes: (json['alertasPendientes'] as num?)?.toInt() ?? 0,
      solicitudesPendientes: (json['solicitudesPendientes'] as num?)?.toInt() ?? 0,
      reemplazosHoy: (json['reemplazosHoy'] as num?)?.toInt() ?? 0,
      actividadesHoy: (json['actividadesHoy'] as num?)?.toInt() ?? 0,
    );
  }

  int get(String clave) => resumen[clave] ?? 0;

  int transporte(String clave) => transporteHoy[clave] ?? 0;
}
