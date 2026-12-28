import 'package:flutter/material.dart';

import '../models/a_cargo.dart';
import '../services/a_cargo_service.dart';
import '../widgets/comunes.dart';
import 'incidencia_form_screen.dart';

class FichaColonoScreen extends StatefulWidget {
  final ColonoResumen colono;

  const FichaColonoScreen({super.key, required this.colono});

  @override
  State<FichaColonoScreen> createState() => _FichaColonoScreenState();
}

class _FichaColonoScreenState extends State<FichaColonoScreen> {
  late Future<FichaColono> _futuro = ACargoService.instance.ficha(widget.colono.dni);

  void _recargar() =>
      setState(() => _futuro = ACargoService.instance.ficha(widget.colono.dni));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: barra(widget.colono.nombreCompleto),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => IncidenciaFormScreen(colono: widget.colono)),
        ),
        icon: const Icon(Icons.edit_note),
        label: const Text('Registrar novedad'),
      ),
      body: Carga(
        futuro: _futuro,
        alReintentar: _recargar,
        contenido: (ficha) => ListaAngosta(
          children: [
            Tarjeta(
              child: ListTile(
                leading: const Icon(Icons.medical_information_outlined, color: Color(0xFFB3261E)),
                title: const Text('Datos de interés y cuidado'),
                subtitle: Text(
                  ficha.datosInteres.isEmpty ? 'No hay indicaciones cargadas.' : ficha.datosInteres,
                  style: const TextStyle(fontSize: 16, color: colorTexto),
                ),
              ),
            ),
            Tarjeta(
              child: ListTile(
                leading: const Icon(Icons.groups_outlined, color: colorPrincipal),
                title: Text('Grupo ${ficha.grupo}'),
                subtitle: Text(
                  '${widget.colono.edad} años · Nacimiento: ${ficha.fechaNacimiento}\nDNI ${widget.colono.dni}',
                ),
              ),
            ),
            if (ficha.contactos.isEmpty)
              const Tarjeta(
                child: ListTile(
                  leading: Icon(Icons.phone_outlined, color: colorPrincipal),
                  title: Text('Sin contactos de responsables cargados'),
                ),
              ),
            for (final contacto in ficha.contactos)
              Tarjeta(
                child: ListTile(
                  leading: const Icon(Icons.phone_outlined, color: colorPrincipal),
                  title: SelectableText(
                    contacto.telefono.isEmpty ? 'Sin teléfono' : contacto.telefono,
                  ),
                  subtitle: Text(
                    contacto.email.isEmpty ? 'Responsable' : 'Responsable · ${contacto.email}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
