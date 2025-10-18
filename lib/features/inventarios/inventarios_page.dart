import 'package:cazuela_chapina_app/features/inventarios/inventario_form.dart';
import 'package:cazuela_chapina_app/features/inventarios/inventario_movimiento_form.dart';
import 'package:cazuela_chapina_app/features/inventarios/inventario_movimiento_historial.dart';
import 'package:cazuela_chapina_app/features/inventarios/inventarios_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/inventario.dart';
import 'package:flutter/material.dart';

class InventariosPage extends StatefulWidget {
  const InventariosPage({super.key});

  @override
  State<InventariosPage> createState() => _InventariosPageState();
}

class _InventariosPageState extends State<InventariosPage> {
  List<Inventario> inventarios = [];
  bool loading = true;

  DateTime fechaInicio = DateTime.now();
  DateTime fechaFin = DateTime.now();

  Future<void> fetchInventarios() async {
    setState(() => loading = true);
    try {
      final data = await InventariosService.getInventario(
        fechaInicio: fechaInicio.toIso8601String().split('T').first,
        fechaFin: fechaFin.toIso8601String().split('T').first,
      );
      setState(() => inventarios = data);
    } catch (e) {
      debugPrint('Error cargando inventario: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error cargando inventarios'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchInventarios();
  }

  void _openInventarioForm({Inventario? selected}) {
    showDialog(
      context: context,
      builder: (_) => InventarioForm(
        selected: selected,
        onSaved: () {
          fetchInventarios();
          Navigator.pop(context);
        },
        onCancel: () => Navigator.pop(context),
      ),
    );
  }

  void _openMovimientoForm(Inventario inv) {
    showDialog(
      context: context,
      builder: (_) => InventarioMovimientoForm(
        inventario: inv,
        onClose: ({bool refresh = false}) {
          Navigator.pop(context);
          if (refresh) {
            fetchInventarios();
          }
        },
      ),
    );
  }

  void _openHistorial(Inventario inv) {
    showDialog(
      context: context,
      builder: (_) => InventarioMovimientoHistorial(
        inventario: inv,
        onClose: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openInventarioForm(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : inventarios.isEmpty
                  ? const Center(child: Text('No hay inventario registrado.'))
                  : ListView.builder(
                      itemCount: inventarios.length,
                      itemBuilder: (_, i) {
                        final inv = inventarios[i];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(
                            vertical: 6,
                            horizontal: 4,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(inv.nombre),
                            subtitle: Text(
                              'Sucursal: ${inv.sucursal} | Categoría: ${categoriasInventario[inv.categoria]} | Unidad: ${unidadMedida[inv.unidad]} | Stock: ${inv.stockActual} | Costo promedio: ${inv.costoPromedio}',
                            ),
                            trailing: Wrap(
                              spacing: 8,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.swap_horiz,
                                    color: Colors.orange,
                                  ),
                                  onPressed: () => _openMovimientoForm(inv),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.history,
                                    color: Colors.blue,
                                  ),
                                  onPressed: () => _openHistorial(inv),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
