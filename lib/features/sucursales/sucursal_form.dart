import 'package:cazuela_chapina_app/features/sucursales/sucursales_service.dart';
import 'package:cazuela_chapina_app/models/sucursal.dart';
import 'package:flutter/material.dart';

class SucursalForm extends StatefulWidget {
  final Sucursal? selected;
  final VoidCallback onSaved;
  final VoidCallback onCancel;

  const SucursalForm({
    super.key,
    this.selected,
    required this.onSaved,
    required this.onCancel,
  });

  @override
  State<SucursalForm> createState() => _SucursalFormState();
}

class _SucursalFormState extends State<SucursalForm> {
  final _formKey = GlobalKey<FormState>();
  late Map<String, dynamic> form;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    form = {
      'nombre': widget.selected?.nombre ?? '',
      'direccion': widget.selected?.direccion ?? '',
      'telefono': widget.selected?.telefono ?? '',
    };
  }

  Future<void> handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => saving = true);
    try {
      if (widget.selected != null) {
        await SucursalesService.updateSucursal(widget.selected!.id, form);
      } else {
        await SucursalesService.createSucursal(form);
      }
      widget.onSaved();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  void handleChange(String key, String value) =>
      setState(() => form[key] = value);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Text(
                widget.selected != null ? 'Editar Sucursal' : 'Nueva Sucursal',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: form['nombre'],
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => v!.isEmpty ? 'Requerido' : null,
                onChanged: (v) => handleChange('nombre', v),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: form['direccion'],
                decoration: InputDecoration(
                  labelText: 'Dirección',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => handleChange('direccion', v),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: form['telefono'],
                decoration: InputDecoration(
                  labelText: 'Teléfono',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => handleChange('telefono', v),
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
                        : Text('Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
