import 'package:cazuela_chapina_app/features/bebidas/bebida_form.dart';
import 'package:cazuela_chapina_app/features/bebidas/bebidas_service.dart';
import 'package:cazuela_chapina_app/helpers/enums.dart';
import 'package:cazuela_chapina_app/models/bebida.dart';
import 'package:flutter/material.dart';

class BebidasPage extends StatefulWidget {
  const BebidasPage({super.key});

  @override
  State<BebidasPage> createState() => _BebidasPageState();
}

class _BebidasPageState extends State<BebidasPage> {
  List<Bebida> bebidas = [];
  bool loading = true;

  Future<void> loadBebidas() async {
    setState(() => loading = true);
    try {
      final data = await BebidasService.getBebidas();
      setState(() => bebidas = data);
    } catch (e) {
      debugPrint("Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar bebidas'),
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
    loadBebidas();
  }

  void handleOpenModal([Bebida? bebida]) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => BebidaForm(selected: bebida, onSaved: loadBebidas),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bebidas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => handleOpenModal(),
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : bebidas.isEmpty
          ? const Center(child: Text('No hay bebidas disponibles'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: MediaQuery.of(context).size.width > 800 ? 3 : 1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 3 / 2,
              ),
              itemCount: bebidas.length,
              itemBuilder: (context, index) {
                final bebida = bebidas[index];
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  color: Colors.blueGrey.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          bebida.nombre,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          bebida.descripcion.isEmpty
                              ? 'Sin descripción'
                              : bebida.descripcion,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: [
                            Chip(
                              label: Text("Tipo: ${tipoBebida[bebida.tipo]}"),
                            ),
                            Chip(
                              label: Text(
                                "Endulzante: ${endulzante[bebida.endulzante]}",
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Toppings: ${(bebida.toppings as List<dynamic>).map((t) => topping[t]).join(', ')}",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Vaso: Q${bebida.precioVaso}",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Jarro: Q${bebida.precioJarro}",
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
                              onPressed: () => handleOpenModal(bebida),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                try {
                                  await BebidasService.deleteBebida(bebida.id);
                                  loadBebidas();
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Bebida deshabilitada'),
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
