// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/comunes.dart';
import 'auditoria_screen.dart';
import 'estadisticas_screen.dart';
import 'incidencias_screen.dart';
import 'login_screen.dart';
import 'mi_grupo_screen.dart';
import 'mis_recorridos_screen.dart';
import 'temporada_screen.dart';
import 'usuario_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    await AuthService.instance.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuario = AuthService.instance.usuarioActual;
    final esAdmin = usuario?.rol == 'admin';

    final modulos = <_Modulo>[
      const _Modulo(
        rol: 'admin',
        titulo: 'Administradores',
        descripcion: 'Gestionar usuarios administradores',
        icono: Icons.admin_panel_settings_outlined,
        color: Color(0xFF2E7D5B),
      ),
      const _Modulo(
        rol: 'coordinador',
        titulo: 'Coordinadores',
        descripcion: 'Gestionar coordinadores de transporte y operación',
        icono: Icons.directions_bus_outlined,
        color: Color(0xFF3A6EA5),
      ),
      const _Modulo(
        rol: 'profesor',
        titulo: 'Profesores',
        descripcion: 'Gestionar docentes y grupos',
        icono: Icons.school_outlined,
        color: Color(0xFF8A5A2B),
      ),
      const _Modulo(
        rol: 'colono',
        titulo: 'Colonos',
        descripcion: 'Gestionar colono/familias inscriptas',
        icono: Icons.groups_outlined,
        color: Color(0xFF7A4E8A),
      ),
    ];

    const incidencias = _AccesoCard(
      titulo: 'Novedades e incidencias',
      descripcion: 'Registrar lo que pasa en la jornada y hacer el seguimiento',
      icono: Icons.event_note_outlined,
      destino: IncidenciasScreen(),
    );
    final accesos = <Widget>[
      ...switch (usuario?.rol) {
        'admin' => const [
            _AccesoCard(
              titulo: 'Estadísticas',
              descripcion: 'Rejunte de información de todas las áreas e informes virtuales',
              icono: Icons.insights_outlined,
              destino: EstadisticasScreen(),
            ),
            _AccesoCard(
              titulo: 'Temporada',
              descripcion: 'Recorridos, grupos etarios y asignación de colonos por edad',
              icono: Icons.calendar_month_outlined,
              destino: TemporadaScreen(),
            ),
            incidencias,
            _AccesoCard(
              titulo: 'Auditoría',
              descripcion: 'Quién consultó o cambió cada dato, y cuándo',
              icono: Icons.history,
              destino: AuditoriaScreen(),
            ),
          ],
        'profesor' => const [
            _AccesoCard(
              titulo: 'Mi grupo',
              descripcion: 'Colonos a tu cargo y sus fichas',
              icono: Icons.groups_outlined,
              destino: MiGrupoScreen(),
            ),
            incidencias,
          ],
        'coordinador' => const [
            _AccesoCard(
              titulo: 'Mis recorridos',
              descripcion: 'Recorridos que tenés asignados de hoy en adelante',
              icono: Icons.directions_bus_outlined,
              destino: MisRecorridosScreen(),
            ),
            incidencias,
          ],
        _ => const <Widget>[],
      },
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D5B),
        foregroundColor: Colors.white,
        title: const Text('Colonia La Segunda'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Container(
        color: const Color(0xFFF6F8F7),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE3E8E5)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: const Color(0xFF2E7D5B).withValues(alpha: 0.12),
                      child: Text(
                        _iniciales(usuario?.nombreCompleto ?? 'U'),
                        style: const TextStyle(
                          color: Color(0xFF2E7D5B),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, ${usuario?.nombre ?? 'usuario'}',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF1F3D33),
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            esAdmin
                                ? 'Ingresaste como administrador. Desde acá podés gestionar usuarios, estadísticas y temporadas.'
                                : 'Ingresaste como ${_nombreRol(usuario?.rol ?? '')}.',
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (accesos.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                esAdmin ? 'Supervisión' : 'Tu trabajo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F3D33),
                    ),
              ),
              const SizedBox(height: 12),
              ...accesos,
            ],
            if (esAdmin) ...[
              const SizedBox(height: 24),
              Text(
                'Gestión de usuarios',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F3D33),
                    ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final ancho = constraints.maxWidth;
                  final columnas = ancho >= 1000
                      ? 4
                      : ancho >= 700
                          ? 2
                          : 1;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: modulos.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columnas,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      mainAxisExtent: 170,
                    ),
                    itemBuilder: (context, index) {
                      final modulo = modulos[index];
                      return _ModuloCard(
                        modulo: modulo,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => UsuarioListScreen(
                                rol: modulo.rol,
                                titulo: modulo.titulo,
                                color: modulo.color,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _iniciales(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (partes.isEmpty) return 'U';
    if (partes.length == 1) return partes.first[0].toUpperCase();
    return (partes[0][0] + partes[1][0]).toUpperCase();
  }

  static String _nombreRol(String rol) {
    switch (rol) {
      case 'admin':
        return 'administrador';
      case 'coordinador':
        return 'coordinador';
      case 'profesor':
        return 'profesor';
      case 'colono':
        return 'colono';
      default:
        return rol;
    }
  }
}

class _AccesoCard extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final IconData icono;
  final Widget destino;

  const _AccesoCard({
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.destino,
  });

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colorPrincipal.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icono, color: colorPrincipal),
        ),
        title: Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w700, color: colorTexto),
        ),
        subtitle: Text(descripcion),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => destino)),
      ),
    );
  }
}

class _Modulo {
  final String rol;
  final String titulo;
  final String descripcion;
  final IconData icono;
  final Color color;

  const _Modulo({
    required this.rol,
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.color,
  });
}

class _ModuloCard extends StatelessWidget {
  final _Modulo modulo;
  final VoidCallback onTap;

  const _ModuloCard({required this.modulo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3E8E5)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: modulo.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(modulo.icono, color: modulo.color),
              ),
              const Spacer(),
              Text(
                modulo.titulo,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1F3D33),
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                modulo.descripcion,
                style: TextStyle(color: Colors.grey[700], fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
