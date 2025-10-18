import 'package:cazuela_chapina_app/features/bebidas/bebidas_page.dart';
import 'package:cazuela_chapina_app/features/combos/combos_page.dart';
import 'package:cazuela_chapina_app/features/dashboard/dashboard_page.dart';
import 'package:cazuela_chapina_app/features/inventarios/inventarios_page.dart';
import 'package:cazuela_chapina_app/features/sucursales/sucursales_page.dart';
import 'package:cazuela_chapina_app/features/usuarios/usuarios_page.dart';
import 'package:cazuela_chapina_app/features/ventas/ventas_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/tamales/tamales_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'providers/auth_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => AuthProvider(), child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    if (auth.isLoading) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cazuela Chapina',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: auth.isAuthenticated ? const HomePage() : const LoginPage(),
      routes: {
        '/login': (_) => const LoginPage(),
        '/home': (_) => const HomePage(),
        '/tamales': (_) => const TamalesPage(),
        '/bebidas': (_) => const BebidasPage(),
        '/combos': (_) => const CombosPage(),
        '/sucursales': (_) => const SucursalesPage(),
        '/usuarios': (_) => const UsuariosPage(),
        '/inventarios': (_) => const InventariosPage(),
        '/ventas': (_) => const VentasPage(),
        '/dashboard': (_) => const DashboardPage(),
      },
    );
  }
}
