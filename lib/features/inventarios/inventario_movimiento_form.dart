import 'package:cazuela_chapina_app/features/inventarios/inventarios_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/inventario.dart';
import 'package:cazuela_chapina_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class InventarioMovimientoForm extends StatefulWidget {
  final Inventario inventario;
  final void Function({bool refresh}) onClose;

  const InventarioMovimientoForm({
    super.key,
    required this.inventario,
    required this.onClose,
  });

  @override
  State<InventarioMovimientoForm> createState() =>
      _InventarioMovimientoFormState();
}

class _InventarioMovimientoFormState extends State<InventarioMovimientoForm> {
  final _formKey = GlobalKey<FormState>();
  int tipo = 0;
  double cantidad = 0;
  String observacion = '';

  Future<void> save() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final int usuarioId = auth.user?['id'] ?? 0;

      await InventariosService.createMovimiento({
        'inventarioId': widget.inventario.id,
        'tipo': tipo,
        'cantidad': cantidad,
        'observacion': observacion,
        'usuarioId': usuarioId,
      });

      widget.onClose(refresh: true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Movimiento guardado correctamente'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error al guardar'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 16,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Movimiento - ${widget.inventario.nombre}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: tipo,
                      decoration: const InputDecoration(
                        labelText: 'Tipo',
                        border: OutlineInputBorder(),
                      ),
                      items: tipoMovimiento.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => tipo = v ?? 0),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Cantidad',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return 'Ingresa una cantidad';
                        if (double.tryParse(v) == null)
                          return 'Cantidad inválida';
                        return null;
                      },
                      onSaved: (v) => cantidad = double.tryParse(v ?? '0') ?? 0,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      decoration: const InputDecoration(
                        labelText: 'Observación',
                        border: OutlineInputBorder(),
                      ),
                      onSaved: (v) => observacion = v ?? '',
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => widget.onClose(refresh: false),
                          child: const Text('Cancelar'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: save,
                          child: const Text('Guardar'),
                        ),
                      ],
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
}
