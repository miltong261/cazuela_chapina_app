import 'package:cazuela_chapina_app/features/bebidas/bebidas_service.dart';
import 'package:cazuela_chapina_app/features/tamales/tamales_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/bebida.dart';
import 'package:cazuela_chapina_app/models/combo.dart';
import 'package:cazuela_chapina_app/models/tamal.dart';
import 'package:flutter/material.dart';

import 'combo_form.dart';
import 'combos_service.dart';

class CombosPage extends StatefulWidget {
  const CombosPage({super.key});

  @override
  State<CombosPage> createState() => _CombosPageState();
}

class _CombosPageState extends State<CombosPage> {
  List<Combo> combos = [];
  List<Tamal> tamales = [];
  List<Bebida> bebidas = [];
  bool loading = true;
  Combo? editing;

  Future<void> loadData() async {
    setState(() => loading = true);
    try {
      final comboData = await CombosService.getCombos();
      final tamalData = await TamalesService.getTamales();
      final bebidaData = await BebidasService.getBebidas();
      setState(() {
        combos = comboData;
        tamales = tamalData;
        bebidas = bebidaData;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando combos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  void openForm([Combo? combo]) async {
    setState(() => editing = combo);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          width: MediaQuery.of(context).size.width * 0.8,
          child: ComboForm(
            selected: editing,
            tamales: tamales,
            bebidas: bebidas,
            onSaved: () {
              Navigator.pop(context);
              loadData();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Combo guardado correctamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            onCancel: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Combos'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => openForm()),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : combos.isEmpty
          ? const Center(child: Text('No hay combos disponibles'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: combos.length,
              itemBuilder: (context, index) {
                final combo = combos[index];
                return Card(
                  color: Colors.green.shade50,
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          combo.nombre,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          combo.descripcion.isEmpty
                              ? 'Sin descripción'
                              : combo.descripcion,
                        ),
                        if (combo.esEstacional)
                          Text(
                            combo.descripcionEstacional.isEmpty
                                ? 'Estacional'
                                : combo.descripcionEstacional,
                            style: const TextStyle(color: Colors.amber),
                          ),
                        const SizedBox(height: 8),
                        Text(
                          'Precio: Q${combo.precio}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tamales:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        ...combo.tamales.map(
                          (t) => Text(
                            "${t.nombre} — ${t.cantidad} ${presentacionTamal[t.presentacion]}",
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Bebidas:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        ...combo.bebidas.map(
                          (b) => Text(
                            "${b.nombre} — ${b.cantidad} ${presentacionBebida[b.presentacion]}",
                          ),
                        ),
                        if (combo.extras.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          const Text(
                            'Extras:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          ...combo.extras.map(
                            (e) => Text("${e.nombre} — ${e.cantidad}"),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => openForm(combo),
                              style: TextButton.styleFrom(
                                backgroundColor: Colors.amber,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Editar'),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                try {
                                  await CombosService.deleteCombo(combo.id);
                                  loadData();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Combo deshabilitado'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Error al deshabilitar: $e',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
