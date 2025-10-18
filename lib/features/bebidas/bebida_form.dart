import 'package:cazuela_chapina_app/features/bebidas/bebidas_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/bebida.dart';
import 'package:flutter/material.dart';

class BebidaForm extends StatefulWidget {
  final Bebida? selected;
  final VoidCallback onSaved;

  const BebidaForm({super.key, this.selected, required this.onSaved});

  @override
  State<BebidaForm> createState() => _BebidaFormState();
}

class _BebidaFormState extends State<BebidaForm> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> form;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    form = {
      'nombre': widget.selected?.nombre ?? '',
      'descripcion': widget.selected?.descripcion ?? '',
      'tipo': widget.selected?.tipo ?? 0,
      'endulzante': widget.selected?.endulzante ?? 0,
      'toppings': widget.selected?.toppings ?? <int>[],
      'precioVaso': widget.selected?.precioVaso ?? 0,
      'precioJarro': widget.selected?.precioJarro ?? 0,
    };
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => saving = true);
    try {
      if (widget.selected != null) {
        await BebidasService.updateBebida(widget.selected!.id, form);
      } else {
        await BebidasService.createBebida(form);
      }
      widget.onSaved();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Bebida guardada correctamente'),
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

  Widget _buildToppings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Toppings", style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: topping.entries.map((e) {
            final isSelected = (form['toppings'] as List<int>).contains(e.key);
            return FilterChip(
              label: Text(e.value),
              selected: isSelected,
              onSelected: (val) {
                final list = List<int>.from(form['toppings']);
                if (val)
                  list.add(e.key);
                else
                  list.remove(e.key);
                setState(() => form['toppings'] = list);
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.selected == null ? "Nueva Bebida" : "Editar Bebida",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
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
                    validator: (v) =>
                        v == null || v.isEmpty ? "Obligatorio" : null,
                    onSaved: (v) => form['nombre'] = v!,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    initialValue: form['descripcion'],
                    decoration: InputDecoration(
                      labelText: "Descripción",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSaved: (v) => form['descripcion'] = v ?? '',
                  ),
                  const SizedBox(height: 8),
                  _buildDropdown("Tipo", "tipo", tipoBebida),
                  const SizedBox(height: 8),
                  _buildDropdown("Endulzante", "endulzante", endulzante),
                  const SizedBox(height: 8),
                  _buildToppings(),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Precio Vaso",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    initialValue: form['precioVaso'].toString(),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? "Obligatorio" : null,
                    onSaved: (v) => form['precioVaso'] = double.parse(v!),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Precio Jarro",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    initialValue: form['precioJarro'].toString(),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? "Obligatorio" : null,
                    onSaved: (v) => form['precioJarro'] = double.parse(v!),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: saving ? null : () => Navigator.pop(context),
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
    );
  }
}
