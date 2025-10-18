import 'package:cazuela_chapina_app/features/roles/roles_service.dart';
import 'package:cazuela_chapina_app/features/sucursales/sucursales_service.dart';
import 'package:cazuela_chapina_app/features/usuarios/usuarios_service.dart';
import 'package:cazuela_chapina_app/models/rol.dart';
import 'package:cazuela_chapina_app/models/sucursal.dart';
import 'package:cazuela_chapina_app/models/usuario.dart';
import 'package:flutter/material.dart';

class UsuarioForm extends StatefulWidget {
  final Usuario? selected;
  final VoidCallback onSaved;

  const UsuarioForm({super.key, this.selected, required this.onSaved});

  @override
  State<UsuarioForm> createState() => _UsuarioFormState();
}

class _UsuarioFormState extends State<UsuarioForm> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> form;
  List<Rol> roles = [];
  List<Sucursal> sucursales = [];
  bool loading = true;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    form = {
      'nombre': widget.selected?.nombre ?? '',
      'email': widget.selected?.email ?? '',
      'rolId': widget.selected?.rolId,
      'sucursalId': widget.selected?.sucursalId,
    };
    loadData();
  }

  Future<void> loadData() async {
    try {
      final results = await Future.wait([
        RolesService.getRoles(),
        SucursalesService.getSucursales(),
      ]);
      if (!mounted) return;
      setState(() {
        roles = results[0] as List<Rol>;
        sucursales = results[1] as List<Sucursal>;
        loading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => loading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error cargando datos: $e')));
      }
    }
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => saving = true);

    try {
      if (widget.selected != null) {
        await UsuariosService.updateUsuario(widget.selected!.id, form);
      } else {
        await UsuariosService.createUsuario(form);
      }

      if (mounted) Navigator.of(context).pop();
      widget.onSaved();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _buildDropdown(
    String label,
    String key,
    List<dynamic> options,
    String Function(dynamic) getLabel,
    int Function(dynamic) getValue,
  ) {
    return DropdownButtonFormField<int>(
      value: form[key],
      onChanged: (v) => setState(() => form[key] = v),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      validator: (v) => v == null ? 'Seleccione una opción' : null,
      items: options
          .map(
            (e) =>
                DropdownMenuItem(value: getValue(e), child: Text(getLabel(e))),
          )
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.selected == null ? "Nuevo Usuario" : "Editar Usuario",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: form['nombre'],
                  decoration: InputDecoration(
                    labelText: "Nombre",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Campo obligatorio' : null,
                  onSaved: (v) => form['nombre'] = v!,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: form['email'],
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Campo obligatorio' : null,
                  onSaved: (v) => form['email'] = v!,
                ),
                const SizedBox(height: 10),
                _buildDropdown(
                  "Rol",
                  "rolId",
                  roles,
                  (r) => r.nombre,
                  (r) => r.id,
                ),
                const SizedBox(height: 10),
                _buildDropdown(
                  "Sucursal",
                  "sucursalId",
                  sucursales,
                  (s) => s.nombre,
                  (s) => s.id,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: saving
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text("Cancelar"),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: saving ? null : save,
                      child: saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Guardar"),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
