import 'package:cazuela_chapina_app/features/inventarios/inventarios_service.dart';
import 'package:cazuela_chapina_app/features/sucursales/sucursales_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/inventario.dart';
import 'package:cazuela_chapina_app/models/sucursal.dart';
import 'package:flutter/material.dart';

class InventarioForm extends StatefulWidget {
  final Inventario? selected;
  final VoidCallback onSaved;
  final VoidCallback onCancel;

  const InventarioForm({
    super.key,
    this.selected,
    required this.onSaved,
    required this.onCancel,
  });

  @override
  State<InventarioForm> createState() => _InventarioFormState();
}

class _InventarioFormState extends State<InventarioForm> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> form;
  bool saving = false;
  List<Sucursal> sucursales = [];

  @override
  void initState() {
    super.initState();
    form = {
      'nombre': widget.selected?.nombre ?? '',
      'categoria': widget.selected?.categoria ?? 0,
      'unidad': widget.selected?.unidad ?? 0,
      'stockActual': widget.selected?.stockActual ?? 0.0,
      'costoPromedio': widget.selected?.costoPromedio ?? 0.0,
      'sucursalId': widget.selected?.sucursalId ?? 0,
    };
    loadSucursales();
  }

  Future<void> loadSucursales() async {
    final data = await SucursalesService.getSucursales();
    setState(() => sucursales = data);
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => saving = true);

    try {
      if (widget.selected != null) {
      } else {
        await InventariosService.createInventario(form);
      }

      widget.onSaved();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Inventario guardado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget _buildDropdown(String label, String key, Map<int, String> options) {
    return DropdownButtonFormField<int>(
      value: form[key],
      onChanged: (v) => setState(() => form[key] = v),
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: options.entries
          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoria = form['categoria'] as int;
    final unidadesDisponibles = unidadesPorCategoria[categoria] ?? [];

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.selected == null
                    ? "Nuevo Inventario"
                    : "Editar Inventario",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      initialValue: form['nombre'],
                      decoration: InputDecoration(
                        labelText: "Nombre",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onSaved: (v) => form['nombre'] = v!,
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<int>(
                      value: form['categoria'],
                      decoration: InputDecoration(
                        labelText: "Categoría",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: categoriasInventario.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          form['categoria'] = v!;
                          form['unidad'] = 0;
                        });
                      },
                    ),
                    const SizedBox(height: 8),

                    if (unidadesDisponibles.isNotEmpty)
                      DropdownButtonFormField<int>(
                        value:
                            unidadesDisponibles.any(
                              (u) => u['value'] == form['unidad'],
                            )
                            ? form['unidad']
                            : null,
                        decoration: InputDecoration(
                          labelText: "Unidad de Medida",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: unidadesDisponibles
                            .map(
                              (u) => DropdownMenuItem<int>(
                                value: u['value'],
                                child: Text(u['label']),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => form['unidad'] = v),
                      )
                    else
                      const SizedBox.shrink(),

                    const SizedBox(height: 8),

                    TextFormField(
                      initialValue: form['stockActual'].toString(),
                      decoration: InputDecoration(
                        labelText: "Stock Inicial",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) =>
                          form['stockActual'] = double.tryParse(v ?? '0') ?? 0,
                    ),
                    const SizedBox(height: 8),

                    TextFormField(
                      initialValue: form['costoPromedio'].toString(),
                      decoration: InputDecoration(
                        labelText: "Costo Promedio",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      onSaved: (v) => form['costoPromedio'] =
                          double.tryParse(v ?? '0') ?? 0,
                    ),
                    const SizedBox(height: 8),

                    DropdownButtonFormField<int>(
                      value: form['sucursalId'] != 0
                          ? form['sucursalId']
                          : null,
                      decoration: InputDecoration(
                        labelText: "Sucursal",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: sucursales
                          .map(
                            (s) => DropdownMenuItem(
                              value: s.id,
                              child: Text(s.nombre),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => form['sucursalId'] = v),
                      validator: (v) => (v == null || v == 0)
                          ? "Seleccione una sucursal"
                          : null,
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: saving ? null : widget.onCancel,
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
            ],
          ),
        ),
      ),
    );
  }
}
