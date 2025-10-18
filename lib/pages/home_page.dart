import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../widgets/sidebar.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final menuItems = [
    {
      'name': 'Dashboard',
      'roles': ['Administrador', 'Supervisor'],
      'route': '/dashboard',
      'icon': Icons.dashboard,
    },
    {
      'name': 'Tamales',
      'roles': ['Administrador'],
      'route': '/tamales',
      'icon': Icons.fastfood,
    },
    {
      'name': 'Bebidas',
      'roles': ['Administrador'],
      'route': '/bebidas',
      'icon': Icons.local_drink,
    },
    {
      'name': 'Combos',
      'roles': ['Administrador'],
      'route': '/combos',
      'icon': Icons.shopping_bag,
    },
    {
      'name': 'Usuarios',
      'roles': ['Administrador'],
      'route': '/usuarios',
      'icon': Icons.person,
    },
    {
      'name': 'Sucursales',
      'roles': ['Administrador'],
      'route': '/sucursales',
      'icon': Icons.store,
    },
    {
      'name': 'Inventarios',
      'roles': ['Administrador', 'Supervisor'],
      'route': '/inventarios',
      'icon': Icons.inventory,
    },
    {
      'name': 'Ventas',
      'roles': ['Administrador', 'Supervisor', 'Vendedor'],
      'route': '/ventas',
      'icon': Icons.point_of_sale,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    final allowedMenu = menuItems
        .where((item) => (item['roles'] as List).contains(auth.role))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Cazuela Chapina - ${auth.nombre}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      drawer: Sidebar(
        menuItems: allowedMenu,
        onSelect: (i) => setState(() => selectedIndex = i),
        selectedIndex: selectedIndex,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '¡Bienvenido al sistema Cazuela Chapina!',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Hola, ${auth.nombre}',
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        auth.role == 'Administrador'
                            ? 'Aquí puedes administrar tus ventas, inventarios, usuarios y más.'
                            : auth.role == 'Vendedor'
                            ? 'Aquí puedes administrar tus ventas.'
                            : auth.role == 'Supervisor'
                            ? 'Aquí puedes ver el dashboard y administrar ventas e inventarios.'
                            : '',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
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
