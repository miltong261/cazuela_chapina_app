import 'package:cazuela_chapina_app/features/tamales/tamales_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/tamal.dart';
import 'package:flutter/material.dart';

class TamalForm extends StatefulWidget {
  final Tamal? selected;
  final VoidCallback onSaved;

  const TamalForm({super.key, this.selected, required this.onSaved});

  @override
  State<TamalForm> createState() => _TamalFormState();
}

class _TamalFormState extends State<TamalForm> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> form;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    form = {
      'nombre': widget.selected?.nombre ?? '',
      'descripcion': widget.selected?.descripcion ?? '',
      'masa': widget.selected?.masa ?? 0,
      'relleno': widget.selected?.relleno ?? 0,
      'envoltura': widget.selected?.envoltura ?? 0,
      'picante': widget.selected?.picante ?? 0,
      'precioUnidad': widget.selected?.precioUnidad ?? 0,
      'precioMediaDocena': widget.selected?.precioMediaDocena ?? 0,
      'precioDocena': widget.selected?.precioDocena ?? 0,
    };
  }

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => saving = true);
    try {
      if (widget.selected != null) {
        await TamalesService.updateTamal(widget.selected!.id, form);
      } else {
        await TamalesService.createTamal(form);
      }
      widget.onSaved();
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tamal guardado correctamente'),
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
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.selected == null ? "Nuevo Tamal" : "Editar Tamal",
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
                  _buildDropdown("Masa", "masa", tipoMasa),
                  const SizedBox(height: 8),
                  _buildDropdown("Relleno", "relleno", tipoRelleno),
                  const SizedBox(height: 8),
                  _buildDropdown("Envoltura", "envoltura", tipoEnvoltura),
                  const SizedBox(height: 8),
                  _buildDropdown("Picante", "picante", nivelPicante),
                  const SizedBox(height: 12),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Precio Unidad",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    initialValue: form['precioUnidad'].toString(),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? "Obligatorio" : null,
                    onSaved: (v) => form['precioUnidad'] = double.parse(v!),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Precio ½ Docena",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    initialValue: form['precioMediaDocena'].toString(),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? "Obligatorio" : null,
                    onSaved: (v) =>
                        form['precioMediaDocena'] = double.parse(v!),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: "Precio Docena",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    initialValue: form['precioDocena'].toString(),
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? "Obligatorio" : null,
                    onSaved: (v) => form['precioDocena'] = double.parse(v!),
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
