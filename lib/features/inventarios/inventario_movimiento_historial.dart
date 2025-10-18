import 'package:cazuela_chapina_app/features/inventarios/inventarios_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/inventario.dart';
import 'package:flutter/material.dart';

class InventarioMovimientoHistorial extends StatefulWidget {
  final Inventario inventario;
  final VoidCallback onClose;

  const InventarioMovimientoHistorial({
    super.key,
    required this.inventario,
    required this.onClose,
  });

  @override
  State<InventarioMovimientoHistorial> createState() =>
      _InventarioMovimientoHistorialState();
}

class _InventarioMovimientoHistorialState
    extends State<InventarioMovimientoHistorial> {
  List<MovimientoInventario> movimientos = [];
  bool loading = true;

  Future<void> fetchMovimientos() async {
    setState(() => loading = true);
    try {
      final data = await InventariosService.getMovimientosInventario(
        widget.inventario.id,
      );
      setState(() => movimientos = data);
    } catch (e) {
      debugPrint('Error cargando movimientos: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error cargando historial'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    fetchMovimientos();
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.of(context).size.height * 0.7;
    final maxWidth = MediaQuery.of(context).size.width * 0.9;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 16,
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 600,
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Historial - ${widget.inventario.nombre}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onClose,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : movimientos.isEmpty
                    ? const Center(
                        child: Text('No hay movimientos registrados.'),
                      )
                    : Scrollbar(
                        thumbVisibility: true,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: MaterialStateProperty.all(
                                Colors.blue.shade50,
                              ),
                              columnSpacing: 20,
                              dividerThickness: 1,
                              columns: const [
                                DataColumn(label: Text('#')),
                                DataColumn(label: Text('Tipo')),
                                DataColumn(label: Text('Cantidad')),
                                DataColumn(label: Text('Observación')),
                                DataColumn(label: Text('Usuario')),
                                DataColumn(label: Text('Fecha')),
                              ],
                              rows: movimientos.asMap().entries.map((e) {
                                final m = e.value;
                                return DataRow(
                                  cells: [
                                    DataCell(Text((e.key + 1).toString())),
                                    DataCell(
                                      Text(tipoMovimiento[m.tipo] ?? '—'),
                                    ),
                                    DataCell(Text(m.cantidad.toString())),
                                    DataCell(
                                      Text(
                                        m.observacion.isNotEmpty
                                            ? m.observacion
                                            : '—',
                                      ),
                                    ),
                                    DataCell(Text(m.usuario)),
                                    DataCell(
                                      Text(
                                        '${m.fecha.toLocal()}'.split('.')[0],
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
