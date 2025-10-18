import 'package:cazuela_chapina_app/features/usuarios/usuario_form.dart';
import 'package:cazuela_chapina_app/features/usuarios/usuarios_service.dart';
import 'package:cazuela_chapina_app/models/usuario.dart';
import 'package:cazuela_chapina_app/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class UsuariosPage extends StatefulWidget {
  const UsuariosPage({super.key});

  @override
  State<UsuariosPage> createState() => _UsuariosPageState();
}

class _UsuariosPageState extends State<UsuariosPage> {
  List<Usuario> usuarios = [];
  bool loading = true;

  Future<void> loadData() async {
    setState(() => loading = true);
    try {
      usuarios = await UsuariosService.getUsuarios();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error cargando usuarios: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void openForm([Usuario? usuario]) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => UsuarioForm(
        selected: usuario,
        onSaved: () {
          loadData();
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Usuario guardado correctamente'),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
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
    final authProvider = Provider.of<AuthProvider>(context);
    final currentUserId = authProvider.user?['id'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usuarios'),
        actions: [
          IconButton(icon: const Icon(Icons.add), onPressed: () => openForm()),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : usuarios.isEmpty
          ? const Center(child: Text('No hay usuarios disponibles'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: usuarios.map((u) {
                  return SizedBox(
                    width: MediaQuery.of(context).size.width > 800
                        ? 250
                        : double.infinity,
                    child: Card(
                      color: u.activo
                          ? Colors.green.shade50
                          : Colors.red.shade50,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              u.nombre,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(u.email, overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 4),
                            Text("Rol: ${u.rol}"),
                            Text("Sucursal: ${u.sucursal}"),
                            const SizedBox(height: 8),
                            Text(
                              u.activo ? 'Activo' : 'Inactivo',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: u.activo ? Colors.green : Colors.red,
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
                                  onPressed: () => openForm(u),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                const SizedBox(width: 8),
                                if (u.id != currentUserId)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      try {
                                        await UsuariosService.deleteUsuario(
                                          u.id,
                                        );
                                        loadData();
                                        if (mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                'Usuario deshabilitado',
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
                                                'Error deshabilitando usuario: $e',
                                              ),
                                              backgroundColor: Colors.red,
                                            ),
                                          );
                                        }
                                      }
                                    },
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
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
