import 'package:cazuela_chapina_app/features/sucursales/sucursales_service.dart';
import 'package:cazuela_chapina_app/features/ventas/venta_detalle.dart';
import 'package:cazuela_chapina_app/features/ventas/venta_form.dart';
import 'package:cazuela_chapina_app/features/ventas/ventas_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/sucursal.dart';
import 'package:cazuela_chapina_app/models/venta.dart';
import 'package:cazuela_chapina_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VentasPage extends StatefulWidget {
  const VentasPage({super.key});

  @override
  State<VentasPage> createState() => _VentasPageState();
}

class _VentasPageState extends State<VentasPage> {
  List<Sucursal> sucursales = [];
  List<Venta> ventas = [];
  bool loading = true;
  bool loadingSucursales = false;

  DateTime fechaInicio = DateTime.now();
  DateTime fechaFin = DateTime.now();
  Sucursal? sucursalSeleccionada;

  @override
  void initState() {
    super.initState();
    loadInitialData();
  }

  Future<void> loadInitialData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final rol = authProvider.user?['rol'] ?? '';
    if (rol != "Vendedor") {
      await loadSucursales();
    }
    await loadVentas();
  }

  Future<void> loadSucursales() async {
    setState(() => loadingSucursales = true);
    try {
      final data = await SucursalesService.getSucursales();
      setState(() {
        sucursales = [
          Sucursal(
            id: 0,
            nombre: 'Todas',
            direccion: '',
            telefono: '',
            activo: true,
          ),
          ...data,
        ];
      });
    } catch (e) {
      debugPrint('Error cargando sucursales: $e');
    } finally {
      setState(() => loadingSucursales = false);
    }
  }

  Future<void> loadVentas() async {
    setState(() => loading = true);
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final rol = authProvider.user?['rol'] ?? '';
      final sucursalId =
          (rol != "Vendedor" &&
              sucursalSeleccionada != null &&
              sucursalSeleccionada!.id != 0)
          ? sucursalSeleccionada!.id
          : null;

      ventas = await VentasService.getVentas(
        fechaInicio: fechaInicio.toIso8601String().split('T').first,
        fechaFin: fechaFin.toIso8601String().split('T').first,
        sucursalId: sucursalId,
      );
    } catch (e) {
      debugPrint('Error cargando ventas: $e');
    } finally {
      setState(() => loading = false);
    }
  }

  void abrirModalVenta() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        contentPadding: const EdgeInsets.all(0),
        content: VentaForm(
          selected: null,
          onSaved: () {
            Navigator.of(dialogContext).pop();
            loadVentas();
          },
          onCancel: () {
            Navigator.of(dialogContext).pop();
          },
        ),
      ),
    );
  }

  void abrirDetalle(Venta venta) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => AlertDialog(
        contentPadding: const EdgeInsets.all(0),
        content: VentaDetalle(
          ventaId: venta.id,
          onClose: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Widget fechaSelector(
    String label,
    DateTime fecha,
    ValueChanged<DateTime> onPick,
  ) {
    return Expanded(
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: fecha,
            firstDate: DateTime(2020),
            lastDate: DateTime.now(),
          );
          if (picked != null) onPick(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          child: Text(fecha.toIso8601String().split('T').first),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final rol = authProvider.user?['rol'] ?? '';
    final isVendedor = rol == "Vendedor";

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ventas'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: abrirModalVenta),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 FILTROS
            Row(
              children: [
                if (!isVendedor)
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<Sucursal>(
                      value: sucursalSeleccionada,
                      decoration: const InputDecoration(
                        labelText: 'Sucursal',
                        border: OutlineInputBorder(),
                      ),
                      isExpanded: true,
                      items: sucursales.map((s) {
                        return DropdownMenuItem<Sucursal>(
                          value: s,
                          child: Text(s.nombre),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          sucursalSeleccionada = value;
                        });
                      },
                    ),
                  ),
                if (!isVendedor) const SizedBox(width: 8),

                fechaSelector(
                  'Fecha Inicio',
                  fechaInicio,
                  (d) => setState(() => fechaInicio = d),
                ),
                const SizedBox(width: 8),
                fechaSelector(
                  'Fecha Fin',
                  fechaFin,
                  (d) => setState(() => fechaFin = d),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: loadVentas,
                  child: const Text('Filtrar'),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // 🔹 TABLA
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ventas.isEmpty
                  ? const Center(child: Text('No hay ventas disponibles'))
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.vertical,
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: constraints.maxWidth,
                              child: DataTable(
                                headingRowColor: MaterialStateProperty.all(
                                  Colors.blue.shade50,
                                ),
                                columns: const [
                                  DataColumn(label: Text('#')),
                                  DataColumn(label: Text('Sucursal')),
                                  DataColumn(label: Text('Cliente')),
                                  DataColumn(label: Text('Fecha')),
                                  DataColumn(label: Text('Tipo')),
                                  DataColumn(label: Text('Total')),
                                  DataColumn(label: Text('Pago')),
                                  DataColumn(label: Text('Acciones')),
                                ],
                                rows: ventas.asMap().entries.map((e) {
                                  final v = e.value;
                                  return DataRow(
                                    cells: [
                                      DataCell(Text((e.key + 1).toString())),
                                      DataCell(Text(v.sucursal)),
                                      DataCell(Text(v.clienteNombre)),
                                      DataCell(
                                        Text(
                                          v.fecha.toLocal().toString().split(
                                            '.',
                                          )[0],
                                        ),
                                      ),
                                      DataCell(Text(tipoVenta[v.tipo] ?? '—')),
                                      DataCell(
                                        Text('Q${v.total.toStringAsFixed(2)}'),
                                      ),
                                      DataCell(Text(tipoPago[v.pago] ?? '—')),
                                      DataCell(
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.amber,
                                          ),
                                          onPressed: () => abrirDetalle(v),
                                          child: const Text('Ver'),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ),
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
