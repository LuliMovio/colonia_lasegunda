// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../services/api_client.dart';
import '../services/usuario_service.dart';

class UsuarioFormScreen extends StatefulWidget {
  final String rol;
  final String titulo;
  final Color color;
  final Usuario? usuario;

  const UsuarioFormScreen({
    super.key,
    required this.rol,
    required this.titulo,
    required this.color,
    this.usuario,
  });

  bool get esEdicion => usuario != null;

  @override
  State<UsuarioFormScreen> createState() => _UsuarioFormScreenState();
}

class _UsuarioFormScreenState extends State<UsuarioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = UsuarioService.instance;

  late final TextEditingController _nombreCtrl;
  late final TextEditingController _apellidoCtrl;
  late final TextEditingController _dniCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _telefonoCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _fechaCtrl;
  late final TextEditingController _direccionCtrl;
  late final TextEditingController _datosCtrl;

  bool _activo = true;
  bool _guardando = false;
  bool _verPassword = false;

  @override
  void initState() {
    super.initState();
    final u = widget.usuario;
    _nombreCtrl = TextEditingController(text: u?.nombre ?? '');
    _apellidoCtrl = TextEditingController(text: u?.apellido ?? '');
    _dniCtrl = TextEditingController(text: u?.dni ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _telefonoCtrl = TextEditingController(text: u?.telefono ?? '');
    _passwordCtrl = TextEditingController();
    _fechaCtrl = TextEditingController(text: u?.fechaNacimiento ?? '');
    _direccionCtrl = TextEditingController(text: u?.direccion ?? '');
    _datosCtrl = TextEditingController(text: u?.datosInteres ?? '');
    _activo = u?.activo ?? true;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _dniCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _passwordCtrl.dispose();
    _fechaCtrl.dispose();
    _direccionCtrl.dispose();
    _datosCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final usuario = Usuario(
      id: widget.usuario?.id,
      nombre: _nombreCtrl.text.trim(),
      apellido: _apellidoCtrl.text.trim(),
      dni: _dniCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      telefono: _telefonoCtrl.text.trim().isEmpty ? null : _telefonoCtrl.text.trim(),
      rol: widget.rol,
      activo: _activo,
      fechaNacimiento: _fechaCtrl.text.trim().isEmpty ? null : _fechaCtrl.text.trim(),
      direccion: _direccionCtrl.text.trim().isEmpty ? null : _direccionCtrl.text.trim(),
      datosInteres: _datosCtrl.text.trim().isEmpty ? null : _datosCtrl.text.trim(),
    );

    try {
      if (widget.esEdicion) {
        await _service.actualizar(
          widget.rol,
          usuario,
          password: _passwordCtrl.text.isEmpty ? null : _passwordCtrl.text,
        );
      } else {
        await _service.crear(widget.rol, usuario, _passwordCtrl.text);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.esEdicion
              ? 'Usuario actualizado correctamente.'
              : 'Usuario creado correctamente.'),
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ocurrió un error al guardar.')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titulo = widget.esEdicion
        ? 'Editar ${_singular(widget.titulo)}'
        : 'Nuevo ${_singular(widget.titulo)}';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: widget.color,
        foregroundColor: Colors.white,
        title: Text(titulo),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _campo(
                      controller: _nombreCtrl,
                      label: 'Nombre',
                      icon: Icons.person_outline,
                      validator: _obligatorio,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 14),
                    _campo(
                      controller: _apellidoCtrl,
                      label: 'Apellido',
                      icon: Icons.person_outline,
                      validator: _obligatorio,
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 14),
                    _campo(
                      controller: _dniCtrl,
                      label: 'DNI',
                      icon: Icons.badge_outlined,
                      validator: _obligatorio,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    _campo(
                      controller: _emailCtrl,
                      label: 'Email',
                      icon: Icons.mail_outline,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Este campo es obligatorio.';
                        }
                        if (!value.contains('@')) return 'Ingresá un email válido.';
                        return null;
                      },
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 14),
                    _campo(
                      controller: _telefonoCtrl,
                      label: 'Teléfono (opcional)',
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    if (widget.rol == 'colono') ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _fechaCtrl,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Fecha de nacimiento',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Este campo es obligatorio.';
                          }
                          return null;
                        },
                        onTap: _seleccionarFecha,
                      ),
                      const SizedBox(height: 14),
                      _campo(
                        controller: _direccionCtrl,
                        label: 'Dirección',
                        icon: Icons.location_on_outlined,
                        validator: _obligatorio,
                      ),
                      const SizedBox(height: 14),
                      _campo(
                        controller: _datosCtrl,
                        label: 'Datos de interés (opcional)',
                        icon: Icons.notes_outlined,
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: !_verPassword,
                      decoration: InputDecoration(
                        labelText: widget.esEdicion
                            ? 'Nueva contraseña (dejar vacío para no cambiar)'
                            : 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => setState(() => _verPassword = !_verPassword),
                          icon: Icon(
                            _verPassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (!widget.esEdicion && (value == null || value.isEmpty)) {
                          return 'La contraseña es obligatoria.';
                        }
                        if (value != null && value.isNotEmpty && value.length < 6) {
                          return 'La contraseña debe tener al menos 6 caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Usuario activo'),
                      subtitle: const Text('Puede iniciar sesión en el sistema'),
                      value: _activo,
                      activeThumbColor: widget.color,
                      activeTrackColor: widget.color.withValues(alpha: 0.5),
                      onChanged: (value) => setState(() => _activo = value),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _guardando ? null : _guardar,
                      style: FilledButton.styleFrom(
                        backgroundColor: widget.color,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: _guardando
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(widget.esEdicion ? 'Guardar cambios' : 'Crear usuario'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _seleccionarFecha() async {
    final ahora = DateTime.now();
    final inicial = DateTime.tryParse(_fechaCtrl.text) ??
        DateTime(ahora.year - 6, ahora.month, ahora.day);

    final fecha = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: DateTime(2010),
      lastDate: DateTime(ahora.year + 1),
    );

    if (fecha != null) {
      _fechaCtrl.text =
          '${fecha.year.toString().padLeft(4, '0')}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
    }
  }

  Widget _campo({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
    );
  }

  String? _obligatorio(String? value) {
    if (value == null || value.trim().isEmpty) return 'Este campo es obligatorio.';
    return null;
  }

  String _singular(String titulo) {
    if (titulo.endsWith('es')) return titulo.substring(0, titulo.length - 2);
    if (titulo.endsWith('s')) return titulo.substring(0, titulo.length - 1);
    return titulo;
  }
}
