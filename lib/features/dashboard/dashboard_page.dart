import 'package:cazuela_chapina_app/features/sucursales/sucursales_service.dart';
import 'package:cazuela_chapina_app/widgets/chart_bart.dart';
import 'package:cazuela_chapina_app/widgets/chart_pie.dart';
import 'package:cazuela_chapina_app/widgets/resumen_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'dashboard_service.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String modoVentas = 'diario';
  DateTime fechaInicio = DateTime.now();
  DateTime fechaFin = DateTime.now();

  int? sucursalId;
  List<dynamic> sucursales = [];
  bool loadingSucursales = false;

  Map<String, dynamic>? utilidades;
  List<dynamic>? ventasData;
  List<dynamic>? tamalesData;
  List<dynamic>? bebidasData;
  Map<String, dynamic>? picanteData;
  List<dynamic>? desperdicioData;

  bool loading = false;

  bool showLLMModal = false;
  String llmTipo = 'ventas';
  bool loadingLLM = false;
  String llmResumen = '';

  @override
  void initState() {
    super.initState();
    fetchSucursales();
    fetchDashboard();
  }

  Future<void> fetchSucursales() async {
    setState(() => loadingSucursales = true);
    try {
      final data = await SucursalesService.getSucursales();
      setState(() => sucursales = data);
    } finally {
      setState(() => loadingSucursales = false);
    }
  }

  Future<void> fetchDashboard() async {
    setState(() => loading = true);
    try {
      final util = await DashboardService.getUtilidades(
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        sucursalId: sucursalId,
      );

      final ventas = await DashboardService.getVentasResumen(
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        modo: modoVentas,
        sucursalId: sucursalId,
      );

      final tamales = await DashboardService.getTamalesMasVendidos(
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        sucursalId: sucursalId,
      );

      final bebidas = await DashboardService.getBebidasPreferidasPorHorario(
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        sucursalId: sucursalId,
      );

      final picante = await DashboardService.getProporcionPicante(
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        sucursalId: sucursalId,
      );

      final desperdicio = await DashboardService.getDesperdicioMateriaPrima(
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        sucursalId: sucursalId,
      );

      setState(() {
        utilidades = util;
        ventasData = ventas['resumen'] ?? [];
        tamalesData = tamales;
        bebidasData = bebidas;
        picanteData = picante;
        desperdicioData = desperdicio;
      });
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> fetchResumenLLM() async {
    setState(() {
      loadingLLM = true;
      llmResumen = '';
    });

    try {
      final data = await DashboardService.getResumenLlm(
        tipo: llmTipo,
        fechaInicio: DateFormat('yyyy-MM-dd').format(fechaInicio),
        fechaFin: DateFormat('yyyy-MM-dd').format(fechaFin),
        modo: modoVentas,
        sucursalId: sucursalId,
      );

      setState(() {
        llmResumen = data['resumen'] ?? 'No hay resumen';
      });
    } catch (e) {
      setState(() => llmResumen = 'Error al generar resumen.');
    } finally {
      setState(() => loadingLLM = false);
    }
  }

  Future<void> selectFecha(BuildContext context, bool inicio) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: inicio ? fechaInicio : fechaFin,
      firstDate: DateTime(2024, 1),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        if (inicio) {
          fechaInicio = picked;
        } else {
          fechaFin = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(title: const Text("Dashboard")),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: fetchDashboard,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DropdownButton<String>(
                              value: modoVentas,
                              items: const [
                                DropdownMenuItem(
                                  value: 'diario',
                                  child: Text('Diario'),
                                ),
                                DropdownMenuItem(
                                  value: 'mensual',
                                  child: Text('Mensual'),
                                ),
                              ],
                              onChanged: (v) => setState(() => modoVentas = v!),
                            ),
                            DropdownButton<int?>(
                              value: sucursalId,
                              hint: const Text("Todas las sucursales"),
                              items: [
                                const DropdownMenuItem<int?>(
                                  value: null,
                                  child: Text("-- Todas --"),
                                ),
                                ...sucursales.map(
                                  (s) => DropdownMenuItem<int?>(
                                    value: s.id,
                                    child: Text(s.nombre),
                                  ),
                                ),
                              ],
                              onChanged: (v) => setState(() => sucursalId = v),
                            ),

                            TextButton.icon(
                              icon: const Icon(Icons.date_range),
                              label: Text(
                                "Inicio: ${DateFormat('dd/MM').format(fechaInicio)}",
                              ),
                              onPressed: () => selectFecha(context, true),
                            ),
                            TextButton.icon(
                              icon: const Icon(Icons.date_range),
                              label: Text(
                                "Fin: ${DateFormat('dd/MM').format(fechaFin)}",
                              ),
                              onPressed: () => selectFecha(context, false),
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.refresh),
                              label: const Text("Actualizar"),
                              onPressed: fetchDashboard,
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton.icon(
                          icon: const Icon(Icons.auto_awesome),
                          label: const Text("Generar Resumen IA"),
                          onPressed: () => setState(() => showLLMModal = true),
                        ),

                        const SizedBox(height: 20),

                        if (utilidades != null)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              ResumenCard(
                                color: Colors.pink.shade100,
                                label: "Tamales",
                                value: "Q${utilidades!['tamales']}",
                              ),
                              ResumenCard(
                                color: Colors.yellow.shade100,
                                label: "Bebidas",
                                value: "Q${utilidades!['bebidas']}",
                              ),
                              ResumenCard(
                                color: Colors.green.shade100,
                                label: "Combos",
                                value: "Q${utilidades!['combos']}",
                              ),
                              ResumenCard(
                                color: Colors.blue.shade100,
                                label: "Total",
                                value: "Q${utilidades!['total']}",
                              ),
                            ],
                          ),

                        const SizedBox(height: 24),

                        if (ventasData != null && ventasData!.isNotEmpty)
                          SizedBox(
                            height: 250,
                            child: ChartBar(
                              title: "Ventas",
                              color: Colors.blue,
                              labels: ventasData!
                                  .map((v) => v['fecha'].toString())
                                  .toList(),
                              values: ventasData!
                                  .map<double>(
                                    (v) =>
                                        ((v['cantidadVentas'] ?? 0).toDouble()),
                                  )
                                  .toList(),
                            ),
                          ),

                        if (tamalesData != null && tamalesData!.isNotEmpty)
                          SizedBox(
                            height: 220,
                            child: ChartBar(
                              title: "Tamales más vendidos",
                              color: Colors.orange,
                              labels: tamalesData!
                                  .map((v) => v['nombre'].toString())
                                  .toList(),
                              values: tamalesData!
                                  .map<double>(
                                    (v) => ((v['cantidadVendida'] ?? 0)
                                        .toDouble()),
                                  )
                                  .toList(),
                              horizontal: true,
                            ),
                          ),

                        if (bebidasData != null && bebidasData!.isNotEmpty)
                          SizedBox(
                            height: 220,
                            child: ChartBar(
                              title: "Bebidas por horario",
                              color: Colors.green,
                              labels: bebidasData!
                                  .map(
                                    (b) => '${b['bebida']} (${b['horario']})',
                                  )
                                  .toList(),
                              values: bebidasData!
                                  .map<double>(
                                    (b) => ((b['cantidadVendida'] ?? 0)
                                        .toDouble()),
                                  )
                                  .toList(),
                              horizontal: true,
                            ),
                          ),

                        if (picanteData != null)
                          SizedBox(
                            height: 220,
                            child: ChartPie(
                              title: "Picante vs No Picante",
                              data: {
                                "Picante": (picanteData!['picante'] ?? 0) * 1.0,
                                "No Picante":
                                    (picanteData!['noPicante'] ?? 0) * 1.0,
                              },
                            ),
                          ),

                        if (desperdicioData != null &&
                            desperdicioData!.isNotEmpty)
                          SizedBox(
                            height: 220,
                            child: ChartBar(
                              title: "Desperdicio Materia Prima",
                              color: Colors.amber,
                              labels: desperdicioData!
                                  .map((d) => d['nombre'].toString())
                                  .toList(),
                              values: desperdicioData!
                                  .map<double>(
                                    (d) =>
                                        ((d['cantidadMerma'] ?? 0).toDouble()),
                                  )
                                  .toList(),
                              horizontal: true,
                            ),
                          ),
                      ],
                    ),
                  ),

                  if (showLLMModal)
                    GestureDetector(
                      onTap: () => setState(() => showLLMModal = false),
                      child: Container(
                        color: Colors.black54,
                        child: Center(
                          child: GestureDetector(
                            onTap: () {},
                            child: Container(
                              width: MediaQuery.of(context).size.width * 0.9,
                              height: MediaQuery.of(context).size.height * 0.8,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    "Generar Resumen",
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue.shade700,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  DropdownButton<String>(
                                    value: llmTipo,
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'ventas',
                                        child: Text('Ventas'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'tamales',
                                        child: Text('Tamales'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'bebidas',
                                        child: Text('Bebidas'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'combos',
                                        child: Text('Proponer combos'),
                                      ),
                                    ],
                                    onChanged: (v) =>
                                        setState(() => llmTipo = v!),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: fetchResumenLLM,
                                    child: Text(
                                      loadingLLM
                                          ? 'Generando...'
                                          : 'Generar Resumen',
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Expanded(
                                    child: SingleChildScrollView(
                                      child: Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[100],
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Text(
                                          llmResumen.isEmpty
                                              ? 'Aquí aparecerá el resumen'
                                              : llmResumen,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: () => setState(() {
                                      showLLMModal = false;
                                      llmResumen = '';
                                    }),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey,
                                    ),
                                    child: const Text("Cerrar"),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
