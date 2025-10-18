import 'package:cazuela_chapina_app/features/bebidas/bebidas_service.dart';
import 'package:cazuela_chapina_app/features/combos/combos_service.dart';
import 'package:cazuela_chapina_app/features/tamales/tamales_service.dart';
import 'package:cazuela_chapina_app/features/ventas/ventas_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/helpers/precios.dart';
import 'package:cazuela_chapina_app/models/venta_item.dart';
import 'package:cazuela_chapina_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VentaForm extends StatefulWidget {
  final Map<String, dynamic>? selected;
  final VoidCallback onSaved;
  final VoidCallback onCancel;

  const VentaForm({
    super.key,
    this.selected,
    required this.onSaved,
    required this.onCancel,
  });

  @override
  State<VentaForm> createState() => _VentaFormPageState();
}

class _VentaFormPageState extends State<VentaForm> {
  final _formKey = GlobalKey<FormState>();

  List tamales = [], bebidas = [], combos = [];
  List<VentaItem> items = [];

  String cliente = '';
  String telefono = '';
  String direccion = '';
  int tipoVentaSeleccionado = 0;
  String mesa = '';
  int tipoPagoSeleccionado = 0;

  String tipoProducto = 'tamal';
  dynamic selectedProducto;
  int? presentacionSeleccionada;
  int cantidad = 1;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final resTamales = await TamalesService.getTamales();
    final resBebidas = await BebidasService.getBebidas();
    final resCombos = await CombosService.getCombos();

    setState(() {
      tamales = resTamales;
      bebidas = resBebidas;
      combos = resCombos;
    });
  }

  void agregarItem() {
    if (selectedProducto == null) return;

    double precio = 0;
    String nombre = '';
    String present = '';

    if (tipoProducto == 'tamal') {
      nombre = selectedProducto.nombre;
      precio = obtenerPrecioTamal(
        selectedProducto,
        (presentacionSeleccionada ?? 0),
      );
      present = presentacionTamal[presentacionSeleccionada ?? 0]!;
    } else if (tipoProducto == 'bebida') {
      nombre = selectedProducto.nombre;
      precio = obtenerPrecioBebida(
        selectedProducto,
        (presentacionSeleccionada ?? 0),
      );
      present = presentacionBebida[presentacionSeleccionada ?? 0]!;
    } else if (tipoProducto == 'combo') {
      nombre = selectedProducto.nombre;
      precio = selectedProducto.precio;
      present = 'Combo';
    }

    final subtotal = precio * cantidad;

    final nuevoItem = VentaItem(
      tipo: tipoProducto,
      nombre: nombre,
      presentacion: present,
      cantidad: cantidad,
      precio: precio,
      subtotal: subtotal,
    );

    setState(() {
      items.add(nuevoItem);
      cantidad = 1;
      presentacionSeleccionada = null;
      selectedProducto = null;
    });
  }

  void eliminarItem(int index) {
    setState(() {
      items.removeAt(index);
    });
  }

  double get total => items.fold(0, (sum, i) => sum + i.subtotal);

  Future<void> guardarVenta() async {
    if (!_formKey.currentState!.validate()) return;

    final tamalesData = items
        .where((i) => i.tipo == 'tamal')
        .map(
          (i) => {
            'tamalId': tamales.firstWhere((t) => t.nombre == i.nombre).id,
            'presentacion': presentacionTamal.entries
                .firstWhere((e) => e.value == i.presentacion)
                .key,
            'cantidad': i.cantidad,
            'precio': i.precio,
          },
        )
        .toList();

    final bebidasData = items
        .where((i) => i.tipo == 'bebida')
        .map(
          (i) => {
            'bebidaId': bebidas.firstWhere((b) => b.nombre == i.nombre).id,
            'presentacion': presentacionBebida.entries
                .firstWhere((e) => e.value == i.presentacion)
                .key,
            'cantidad': i.cantidad,
            'precio': i.precio,
          },
        )
        .toList();

    final combosData = items
        .where((i) => i.tipo == 'combo')
        .map(
          (i) => {
            'comboId': combos.firstWhere((c) => c.nombre == i.nombre).id,
            'cantidad': i.cantidad,
            'precio': i.precio,
          },
        )
        .toList();

    final auth = Provider.of<AuthProvider>(context, listen: false);
    final int usuarioId = auth.user?['id'] ?? 0;
    final int sucursalId = auth.user?['sucursalId'] ?? 0;

    final data = {
      'clienteNombre': cliente,
      'clienteTelefono': telefono,
      'clienteDireccion': direccion,
      'usuarioId': usuarioId,
      'sucursalId': sucursalId,
      'tipo': tipoVentaSeleccionado,
      'mesa': tipoVentaSeleccionado == 2 ? mesa : '',
      'pago': tipoPagoSeleccionado,
      'tamales': tamalesData,
      'bebidas': bebidasData,
      'combos': combosData,
    };

    try {
      await VentasService.createVenta(data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Venta guardada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
      widget.onSaved();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error guardando venta: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      debugPrint('data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    List productos = tipoProducto == 'tamal'
        ? tamales
        : tipoProducto == 'bebida'
        ? bebidas
        : combos;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        decoration: const InputDecoration(labelText: 'Cliente'),
                        onChanged: (v) => cliente = v,
                        validator: (v) =>
                            v!.isEmpty ? 'Ingresa nombre del cliente' : null,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Teléfono',
                              ),
                              onChanged: (v) => telefono = v,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Dirección',
                              ),
                              onChanged: (v) => direccion = v,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: ['tamal', 'bebida', 'combo'].map((tipo) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: tipoProducto == tipo
                                    ? Colors.blue
                                    : Colors.grey[300],
                              ),
                              onPressed: () => setState(() {
                                tipoProducto = tipo;
                                selectedProducto = null;
                                presentacionSeleccionada = null;
                              }),
                              child: Text(
                                tipo.toUpperCase(),
                                style: TextStyle(
                                  color: tipoProducto == tipo
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: DropdownButtonFormField(
                              value: selectedProducto,
                              items: productos
                                  .map(
                                    (p) => DropdownMenuItem(
                                      value: p,
                                      child: Text(p.nombre),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => selectedProducto = v),
                              decoration: const InputDecoration(
                                labelText: 'Producto',
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          if (tipoProducto != 'combo')
                            Expanded(
                              flex: 2,
                              child: DropdownButtonFormField<int>(
                                value: presentacionSeleccionada,
                                decoration: const InputDecoration(
                                  labelText: 'Presentación',
                                ),
                                items:
                                    (tipoProducto == 'tamal'
                                            ? presentacionTamal
                                            : presentacionBebida)
                                        .entries
                                        .map(
                                          (e) => DropdownMenuItem(
                                            value: e.key,
                                            child: Text(e.value),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (v) {
                                  if (v != null)
                                    setState(
                                      () => presentacionSeleccionada = v,
                                    );
                                },
                              ),
                            ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 80,
                            child: TextFormField(
                              decoration: const InputDecoration(
                                labelText: 'Cant.',
                              ),
                              keyboardType: TextInputType.number,
                              initialValue: cantidad.toString(),
                              onChanged: (v) => cantidad = int.tryParse(v) ?? 1,
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton(
                            onPressed: agregarItem,
                            child: const Icon(Icons.add),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (items.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowColor: MaterialStateProperty.all(
                      Colors.blue.shade50,
                    ),
                    columns: const [
                      DataColumn(label: Text('Tipo')),
                      DataColumn(label: Text('Producto')),
                      DataColumn(label: Text('Presentación')),
                      DataColumn(label: Text('Cantidad')),
                      DataColumn(label: Text('Precio')),
                      DataColumn(label: Text('Subtotal')),
                      DataColumn(label: Text('Acción')),
                    ],
                    rows: items
                        .asMap()
                        .entries
                        .map(
                          (e) => DataRow(
                            cells: [
                              DataCell(Text(e.value.tipo)),
                              DataCell(Text(e.value.nombre)),
                              DataCell(Text(e.value.presentacion)),
                              DataCell(
                                SizedBox(
                                  width: 50,
                                  child: TextFormField(
                                    initialValue: e.value.cantidad.toString(),
                                    keyboardType: TextInputType.number,
                                    onChanged: (v) {
                                      setState(() {
                                        e.value.cantidad = int.tryParse(v) ?? 1;
                                        e.value.subtotal =
                                            e.value.cantidad * e.value.precio;
                                      });
                                    },
                                  ),
                                ),
                              ),
                              DataCell(
                                Text('Q${e.value.precio.toStringAsFixed(2)}'),
                              ),
                              DataCell(
                                Text('Q${e.value.subtotal.toStringAsFixed(2)}'),
                              ),
                              DataCell(
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  onPressed: () => eliminarItem(e.key),
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),

              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Total: Q${total.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: tipoVentaSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de Venta',
                      ),
                      items: tipoVenta.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null)
                          setState(() => tipoVentaSeleccionado = v);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (tipoVentaSeleccionado == 2)
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Número de Mesa',
                        ),
                        onChanged: (v) => mesa = v,
                      ),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: tipoPagoSeleccionado,
                      decoration: const InputDecoration(
                        labelText: 'Tipo de Pago',
                      ),
                      items: tipoPago.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => tipoPagoSeleccionado = v);
                      },
                    ),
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
                  const SizedBox(width: 16),
                  ElevatedButton(
                    onPressed: guardarVenta,
                    child: const Text('Guardar Venta'),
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

void abrirModalVenta(BuildContext context, VoidCallback reloadVentas) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      content: VentaForm(
        selected: null,
        onSaved: () {
          Navigator.of(context).pop();
          reloadVentas();
        },
        onCancel: () => Navigator.of(context).pop(),
      ),
    ),
  );
}
