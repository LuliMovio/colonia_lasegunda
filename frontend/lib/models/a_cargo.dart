/// Lo que cada docente o coordinador tiene asignado.
class GrupoACargo {
  final int id;
  final String nombre;
  final String temporada;

  const GrupoACargo({required this.id, required this.nombre, required this.temporada});

  factory GrupoACargo.fromJson(Map<String, dynamic> json) => GrupoACargo(
        id: json['id'] as int,
        nombre: json['nombre']?.toString() ?? '',
        temporada: json['temporada']?.toString() ?? '',
      );
}

class ColonoResumen {
  final String dni;
  final String nombre;
  final String apellido;
  final int edad;
  final bool tieneDatosInteres;

  const ColonoResumen({
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.edad,
    required this.tieneDatosInteres,
  });

  String get nombreCompleto => '$apellido, $nombre';

  factory ColonoResumen.fromJson(Map<String, dynamic> json) => ColonoResumen(
        dni: json['dni'].toString(),
        nombre: json['nombre']?.toString() ?? '',
        apellido: json['apellido']?.toString() ?? '',
        edad: json['edad'] as int? ?? 0,
        tieneDatosInteres: json['tieneDatosInteres'] == true,
      );
}

class ContactoResponsable {
  final String telefono;
  final String email;

  const ContactoResponsable({required this.telefono, required this.email});

  factory ContactoResponsable.fromJson(Map<String, dynamic> json) => ContactoResponsable(
        telefono: json['telefono']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
}

class FichaColono {
  final String nombreCompleto;
  final String fechaNacimiento;
  final String grupo;
  final String datosInteres;
  final List<ContactoResponsable> contactos;

  const FichaColono({
    required this.nombreCompleto,
    required this.fechaNacimiento,
    required this.grupo,
    required this.datosInteres,
    required this.contactos,
  });

  factory FichaColono.fromJson(Map<String, dynamic> json) => FichaColono(
        nombreCompleto: '${json['apellido']}, ${json['nombre']}',
        fechaNacimiento: json['fechaNacimiento']?.toString() ?? '',
        grupo: json['grupo']?.toString() ?? '',
        datosInteres: json['datosInteres']?.toString().trim() ?? '',
        contactos: (json['contactos'] as List<dynamic>? ?? [])
            .map((e) => ContactoResponsable.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class RecorridoACargo {
  final int id;
  final int idRecorrido;
  final String numero;
  final String descripcion;
  final String zona;
  final String fecha;

  const RecorridoACargo({
    required this.id,
    required this.idRecorrido,
    required this.numero,
    required this.descripcion,
    required this.zona,
    required this.fecha,
  });

  String get titulo => numero.isEmpty ? 'Recorrido' : 'Recorrido $numero';

  factory RecorridoACargo.fromJson(Map<String, dynamic> json) => RecorridoACargo(
        id: json['id'] as int,
        idRecorrido: json['idRecorrido'] as int,
        numero: json['numero']?.toString() ?? '',
        descripcion: json['descripcion']?.toString() ?? '',
        zona: json['zona']?.toString() ?? '',
        fecha: json['fecha']?.toString() ?? '',
      );
}
