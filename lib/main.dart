import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/navigation/app_routes.dart';
import 'features/users/presentation/providers/auth_provider.dart';

void main() {
  // Inicializamos nuestra Inyección de Dependencias Manual
  ServiceLocator().setup();

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MultiProvider(
        providers: [
          // Creamos el Provider inyectando el repositorio desde el ServiceLocator
          ChangeNotifierProvider(
            create: (_) => AuthProvider(
              repository: ServiceLocator().authRepository,
            ),
          ),
        ],
        child: const MiAgendaApp(),
      ),
    ),
  );
}

class MiAgendaApp extends StatelessWidget {
  const MiAgendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi Agenda App',
      // Soporte para Device Preview (requisito)
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,

      // Material Theme 3.0 (requisito)
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        fontFamily: 'Roboto', // Asegura consistencia tipográfica
      ),

      // Navegación 1.0 (requisito)
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}