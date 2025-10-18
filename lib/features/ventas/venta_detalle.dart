import 'package:cazuela_chapina_app/features/ventas/ventas_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/venta.dart';
import 'package:flutter/material.dart';

class VentaDetalle extends StatefulWidget {
  final int ventaId;
  final VoidCallback onClose;

  const VentaDetalle({super.key, required this.ventaId, required this.onClose});

  @override
  State<VentaDetalle> createState() => _VentaDetalleState();
}

class _VentaDetalleState extends State<VentaDetalle> {
  Venta? venta;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadVenta();
  }

  Future<void> loadVenta() async {
    try {
      final data = await VentasService.getVenta(widget.ventaId);
      setState(() {
        venta = data;
      });
    } catch (e) {
      debugPrint('Error cargando venta: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  Widget buildSectionCard({required String title, required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  Widget buildTable(List items, List<String> headers, List<List<String>> rows) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: MaterialStateProperty.all(Colors.blue.shade50),
        columns: headers.map((h) => DataColumn(label: Text(h))).toList(),
        rows: rows
            .map(
              (r) => DataRow(cells: r.map((c) => DataCell(Text(c))).toList()),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (venta == null) {
      return const Center(child: Text('No se encontró la venta.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detalle de Venta #${venta!.id}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
          const SizedBox(height: 16),

          buildSectionCard(
            title: 'Información General',
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Usuario:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        venta!.usuario,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Teléfono:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        venta!.clienteTelefono ?? 'N/A',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sucursal:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        venta!.sucursal,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Dirección:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        venta!.clienteDireccion ?? 'N/A',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Cliente:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        venta!.clienteNombre,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Fecha:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        venta!.fecha.toLocal().toString().split('.')[0],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Tipo:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tipoVenta[venta!.tipo] ?? '-',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Pago:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        tipoPago[venta!.pago] ?? '-',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          if (venta!.tamales.isNotEmpty)
            buildSectionCard(
              title: 'Tamales',
              child: buildTable(
                venta!.tamales,
                [
                  '#',
                  'Nombre',
                  'Presentación',
                  'Cantidad',
                  'Precio',
                  'Subtotal',
                ],
                venta!.tamales.asMap().entries.map((entry) {
                  final i = entry.key;
                  final t = entry.value;
                  return [
                    '${i + 1}',
                    t.nombre,
                    presentacionTamal[t.presentacion] ?? '',
                    t.cantidad.toString(),
                    'Q${t.precio.toStringAsFixed(2)}',
                    'Q${(t.cantidad * t.precio).toStringAsFixed(2)}',
                  ];
                }).toList(),
              ),
            ),

          if (venta!.bebidas.isNotEmpty)
            buildSectionCard(
              title: 'Bebidas',
              child: buildTable(
                venta!.bebidas,
                [
                  '#',
                  'Nombre',
                  'Presentación',
                  'Cantidad',
                  'Precio',
                  'Subtotal',
                ],
                venta!.bebidas.asMap().entries.map((entry) {
                  final i = entry.key;
                  final b = entry.value;
                  return [
                    '${i + 1}',
                    b.nombre,
                    presentacionBebida[b.presentacion] ?? '',
                    b.cantidad.toString(),
                    'Q${b.precio.toStringAsFixed(2)}',
                    'Q${(b.cantidad * b.precio).toStringAsFixed(2)}',
                  ];
                }).toList(),
              ),
            ),

          if (venta!.combos.isNotEmpty)
            buildSectionCard(
              title: 'Combos',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: venta!.combos.asMap().entries.map((entry) {
                  final i = entry.key;
                  final c = entry.value;
                  return Card(
                    elevation: 1,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          buildTable(
                            [c],
                            ['#', 'Nombre', 'Cantidad', 'Precio', 'Subtotal'],
                            [
                              [
                                '${i + 1}',
                                c.nombre,
                                c.cantidad.toString(),
                                'Q${c.precio.toStringAsFixed(2)}',
                                'Q${(c.cantidad * c.precio).toStringAsFixed(2)}',
                              ],
                            ],
                          ),
                          if (c.detalles?.tamales.isNotEmpty ?? false)
                            Padding(
                              padding: const EdgeInsets.only(left: 8, top: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Tamales:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  ...c.detalles!.tamales.map(
                                    (t) => Text(
                                      '${t.nombre} - ${presentacionTamal[t.presentacion] ?? ''} - Cantidad: ${t.cantidad}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (c.detalles?.bebidas.isNotEmpty ?? false)
                            Padding(
                              padding: const EdgeInsets.only(left: 8, top: 4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Bebidas:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  ...c.detalles!.bebidas.map(
                                    (b) => Text(
                                      '${b.nombre} - ${presentacionBebida[b.presentacion] ?? ''} - Cantidad: ${b.cantidad}',
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Total: Q${venta!.total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.blue,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: widget.onClose,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
              child: const Text('Cerrar'),
            ),
          ),
        ],
      ),
    );
  }
}
