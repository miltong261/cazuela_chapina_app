import 'package:cazuela_chapina_app/features/tamales/tamal_form.dart';
import 'package:cazuela_chapina_app/features/tamales/tamales_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/tamal.dart';
import 'package:flutter/material.dart';

class TamalesPage extends StatefulWidget {
  const TamalesPage({super.key});

  @override
  State<TamalesPage> createState() => _TamalesPageState();
}

class _TamalesPageState extends State<TamalesPage> {
  List<Tamal> tamales = [];
  bool loading = true;

  Future<void> loadTamales() async {
    setState(() => loading = true);
    try {
      final data = await TamalesService.getTamales();
      setState(() => tamales = data);
    } catch (e) {
      debugPrint("Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar tamales'),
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
    loadTamales();
  }

  void openForm([Tamal? tamal]) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => TamalForm(selected: tamal, onSaved: loadTamales),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tamales'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => openForm()),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : tamales.isEmpty
          ? const Center(child: Text('No hay tamales disponibles'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3 / 2,
              ),
              itemCount: tamales.length,
              itemBuilder: (context, index) {
                final tamal = tamales[index];
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.orange.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tamal.nombre,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tamal.descripcion.isEmpty
                              ? 'Sin descripción'
                              : tamal.descripcion,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: [
                            Chip(label: Text("Masa: ${tipoMasa[tamal.masa]}")),
                            Chip(
                              label: Text(
                                "Relleno: ${tipoRelleno[tamal.relleno]}",
                              ),
                            ),
                            Chip(
                              label: Text(
                                "Envoltura: ${tipoEnvoltura[tamal.envoltura]}",
                              ),
                            ),
                            Chip(
                              label: Text(
                                "Picante: ${nivelPicante[tamal.picante]}",
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Unidad: Q${tamal.precioUnidad}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "½ Docena: Q${tamal.precioMediaDocena}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Docena: Q${tamal.precioDocena}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.amber),
                              onPressed: () => openForm(tamal),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                try {
                                  await TamalesService.deleteTamal(tamal.id);
                                  loadTamales();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Tamal deshabilitado'),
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
