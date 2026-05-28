import 'package:agenda/features/agenda/presentation/pages/dashboard_page.dart';
import 'package:flutter/material.dart';
import '../../features/users/presentation/pages/login_page.dart';

class AppRoutes {
  // Constantes de rutas para evitar errores de tipeo
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());


      case dashboard:
        return MaterialPageRoute(builder: (_) => const DashboardPage());
    // Aquí agregaremos las demás rutas a medida que construyamos los features
    // case register:
    //   return MaterialPageRoute(builder: (_) => const RegisterPage());

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Ruta no encontrada: ${settings.name}')),
          ),
        );
    }
  }
}