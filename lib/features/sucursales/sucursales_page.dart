import 'package:cazuela_chapina_app/features/sucursales/sucursal_form.dart';
import 'package:cazuela_chapina_app/features/sucursales/sucursales_service.dart';
import 'package:cazuela_chapina_app/models/sucursal.dart';
import 'package:cazuela_chapina_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SucursalesPage extends StatefulWidget {
  const SucursalesPage({super.key});

  @override
  State<SucursalesPage> createState() => _SucursalesPageState();
}

class _SucursalesPageState extends State<SucursalesPage> {
  List<Sucursal> sucursales = [];
  bool loading = true;
  Sucursal? editing;

  Future<void> loadSucursales() async {
    setState(() => loading = true);
    try {
      final data = await SucursalesService.getSucursales();
      setState(() => sucursales = data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando sucursales: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => loading = false);
    }
  }

  void openForm([Sucursal? sucursal]) async {
    setState(() => editing = sucursal);
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(20),
          width: MediaQuery.of(context).size.width > 800
              ? 400
              : double.infinity,
          child: SucursalForm(
            selected: editing,
            onSaved: () {
              Navigator.pop(context);
              loadSucursales();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sucursal guardada correctamente'),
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
    loadSucursales();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final int userSucursalId = authProvider.user?['sucursalId'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sucursales'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => openForm()),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : sucursales.isEmpty
          ? const Center(child: Text('No hay sucursales disponibles'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: sucursales.map((sucursal) {
                  return SizedBox(
                    width: MediaQuery.of(context).size.width > 800
                        ? 250
                        : double.infinity,
                    child: Card(
                      color: sucursal.activo
                          ? Colors.blue.shade50
                          : Colors.grey.shade200,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sucursal.nombre,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (sucursal.direccion.isNotEmpty)
                              Text(sucursal.direccion),
                            if (sucursal.telefono.isNotEmpty)
                              Text('Tel: ${sucursal.telefono}'),
                            const SizedBox(height: 8),
                            Text(
                              sucursal.activo ? 'Activa' : 'Inactiva',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: sucursal.activo
                                    ? Colors.green
                                    : Colors.red,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.amber,
                                  ),
                                  onPressed: () => openForm(sucursal),
                                ),
                                const SizedBox(width: 8),
                                if (sucursal.id != userSucursalId)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await SucursalesService.deleteSucursal(
                                          sucursal.id,
                                        );
                                        loadSucursales();
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Sucursal deshabilitada',
                                              ),
                                              backgroundColor: Colors.green,
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Error deshabilitando sucursal: $e',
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
                    ),
                  );
                }).toList(),
              ),
            ),
    );
  }
}
