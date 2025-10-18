import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/bebida.dart';
import 'package:cazuela_chapina_app/models/combo.dart';
import 'package:cazuela_chapina_app/models/tamal.dart';
import 'package:flutter/material.dart';

import 'combos_service.dart';

class ComboForm extends StatefulWidget {
  final Combo? selected;
  final List<Tamal> tamales;
  final List<Bebida> bebidas;
  final VoidCallback onSaved;
  final VoidCallback onCancel;

  const ComboForm({
    super.key,
    this.selected,
    required this.tamales,
    required this.bebidas,
    required this.onSaved,
    required this.onCancel,
  });

  @override
  State<ComboForm> createState() => _ComboFormState();
}

class _ComboFormState extends State<ComboForm> {
  final _formKey = GlobalKey<FormState>();
  late Combo form;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    form =
        widget.selected ??
        Combo(
          id: 0,
          nombre: '',
          descripcion: '',
          esEstacional: false,
          descripcionEstacional: '',
          tamales: [],
          bebidas: [],
          extras: [],
          precio: 0,
        );
  }

  Future<void> handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);
    try {
      if (widget.selected != null) {
        await CombosService.updateCombo(form.id, form.toJson());
      } else {
        await CombosService.createCombo(form.toJson());
      }
      widget.onSaved();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.selected == null ? 'Nuevo Combo' : 'Editar Combo',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextFormField(
              initialValue: form.nombre,
              decoration: InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              onChanged: (v) => form.nombre = v,
            ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: form.descripcion,
              decoration: InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (v) => form.descripcion = v,
            ),
            SwitchListTile(
              title: const Text('Es Estacional'),
              value: form.esEstacional,
              onChanged: (v) => setState(() => form.esEstacional = v),
            ),
            if (form.esEstacional)
              TextFormField(
                initialValue: form.descripcionEstacional,
                decoration: InputDecoration(
                  labelText: 'Descripción Estacional',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => form.descripcionEstacional = v,
              ),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: form.precio.toString(),
              decoration: InputDecoration(
                labelText: 'Precio',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? 'Requerido' : null,
              onChanged: (v) => form.precio = double.tryParse(v) ?? form.precio,
            ),
            const SizedBox(height: 16),

            ExpansionTile(
              title: const Text('Tamales'),
              children: widget.tamales.map((t) {
                final tamalInForm = form.tamales.firstWhere(
                  (ft) => ft.tamalId == t.id,
                  orElse: () => ComboTamal(
                    tamalId: t.id,
                    nombre: t.nombre,
                    cantidad: 1,
                    presentacion: 0,
                  ),
                );
                final isSelected = form.tamales.any((ft) => ft.tamalId == t.id);

                return ListTile(
                  title: Text(t.nombre),
                  trailing: isSelected
                      ? IconButton(
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.red,
                          ),
                          onPressed: () => setState(
                            () => form.tamales.removeWhere(
                              (ft) => ft.tamalId == t.id,
                            ),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green,
                          ),
                          onPressed: () =>
                              setState(() => form.tamales.add(tamalInForm)),
                        ),
                  subtitle: isSelected
                      ? Row(
                          children: [
                            SizedBox(
                              width: 60,
                              child: TextFormField(
                                initialValue: tamalInForm.cantidad.toString(),
                                keyboardType: TextInputType.number,
                                onChanged: (v) =>
                                    tamalInForm.cantidad = int.tryParse(v) ?? 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<int>(
                              value: tamalInForm.presentacion,
                              items: presentacionTamal.entries
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e.key,
                                      child: Text(e.value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null)
                                  setState(() => tamalInForm.presentacion = v);
                              },
                            ),
                          ],
                        )
                      : null,
                );
              }).toList(),
            ),

            ExpansionTile(
              title: const Text('Bebidas'),
              children: widget.bebidas.map((b) {
                final bebidaInForm = form.bebidas.firstWhere(
                  (fb) => fb.bebidaId == b.id,
                  orElse: () => ComboBebida(
                    bebidaId: b.id,
                    nombre: b.nombre,
                    cantidad: 1,
                    presentacion: 0,
                  ),
                );
                final isSelected = form.bebidas.any(
                  (fb) => fb.bebidaId == b.id,
                );

                return ListTile(
                  title: Text(b.nombre),
                  trailing: isSelected
                      ? IconButton(
                          icon: const Icon(
                            Icons.remove_circle,
                            color: Colors.red,
                          ),
                          onPressed: () => setState(
                            () => form.bebidas.removeWhere(
                              (fb) => fb.bebidaId == b.id,
                            ),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(
                            Icons.add_circle,
                            color: Colors.green,
                          ),
                          onPressed: () =>
                              setState(() => form.bebidas.add(bebidaInForm)),
                        ),
                  subtitle: isSelected
                      ? Row(
                          children: [
                            SizedBox(
                              width: 60,
                              child: TextFormField(
                                initialValue: bebidaInForm.cantidad.toString(),
                                keyboardType: TextInputType.number,
                                onChanged: (v) => bebidaInForm.cantidad =
                                    int.tryParse(v) ?? 1,
                              ),
                            ),
                            const SizedBox(width: 8),
                            DropdownButton<int>(
                              value: bebidaInForm.presentacion,
                              items: presentacionBebida.entries
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e.key,
                                      child: Text(e.value),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null)
                                  setState(() => bebidaInForm.presentacion = v);
                              },
                            ),
                          ],
                        )
                      : null,
                );
              }).toList(),
            ),

            ExpansionTile(
              title: const Text('Extras'),
              children: [
                ...form.extras.asMap().entries.map((e) {
                  final idx = e.key;
                  final extra = e.value;
                  return Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          initialValue: extra.nombre,
                          decoration: const InputDecoration(
                            labelText: 'Nombre extra',
                          ),
                          onChanged: (v) => extra.nombre = v,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 60,
                        child: TextFormField(
                          initialValue: extra.cantidad.toString(),
                          keyboardType: TextInputType.number,
                          onChanged: (v) =>
                              extra.cantidad = int.tryParse(v) ?? 1,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.remove_circle,
                          color: Colors.red,
                        ),
                        onPressed: () =>
                            setState(() => form.extras.removeAt(idx)),
                      ),
                    ],
                  );
                }),
                TextButton.icon(
                  onPressed: () => setState(
                    () => form.extras.add(ComboExtra(nombre: '', cantidad: 1)),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Añadir extra'),
                ),
              ],
            ),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: widget.onCancel,
                  child: const Text('Cancelar'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: saving ? null : handleSubmit,
                  child: saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text("Guardar"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
