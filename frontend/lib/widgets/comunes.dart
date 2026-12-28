import 'package:flutter/material.dart';

import '../services/api_client.dart';

const colorPrincipal = Color(0xFF2E7D5B);
const colorTexto = Color(0xFF1F3D33);
const colorBorde = Color(0xFFE3E8E5);

String mensajeDeError(Object? error) =>
    error is ApiException ? error.message : 'No se pudo conectar con el servidor.';

/// Barra superior con el color de la aplicación.
AppBar barra(String titulo, {List<Widget>? acciones}) => AppBar(
      backgroundColor: colorPrincipal,
      foregroundColor: Colors.white,
      title: Text(titulo),
      actions: acciones,
    );

/// Muestra la espera, el error con reintento o el contenido ya cargado.
class Carga<T> extends StatelessWidget {
  final Future<T> futuro;
  final VoidCallback alReintentar;
  final Widget Function(T datos) contenido;

  const Carga({
    super.key,
    required this.futuro,
    required this.alReintentar,
    required this.contenido,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: futuro,
      builder: (context, estado) {
        if (estado.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (estado.hasError) {
          return Aviso(
            icono: Icons.error_outline,
            texto: mensajeDeError(estado.error),
            accion: OutlinedButton(onPressed: alReintentar, child: const Text('Reintentar')),
          );
        }
        return contenido(estado.data as T);
      },
    );
  }
}

class Aviso extends StatelessWidget {
  final IconData icono;
  final String texto;
  final Widget? accion;

  const Aviso({super.key, required this.icono, required this.texto, this.accion});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 44, color: Colors.grey[600]),
            const SizedBox(height: 12),
            Text(texto, textAlign: TextAlign.center),
            if (accion != null) ...[const SizedBox(height: 12), accion!],
          ],
        ),
      ),
    );
  }
}

/// Lista centrada con ancho cómodo de lectura también en computadora.
class ListaAngosta extends StatelessWidget {
  final List<Widget> children;

  const ListaAngosta({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, medidas) {
        final lado = medidas.maxWidth > 752 ? (medidas.maxWidth - 720) / 2 : 16.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(lado, 16, lado, 96),
          children: children,
        );
      },
    );
  }
}

class Tarjeta extends StatelessWidget {
  final Widget child;

  const Tarjeta({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: colorBorde),
      ),
      child: child,
    );
  }
}
