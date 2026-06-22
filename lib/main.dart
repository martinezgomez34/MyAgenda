import 'package:agenda/features/agenda/presentation/providers/agenda_provider.dart';
import 'package:agenda/features/group/presentation/provider/group_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';
import 'package:provider/provider.dart';

import 'core/di/service_locator.dart';
import 'core/navigation/app_routes.dart';
import 'features/users/presentation/providers/auth_provider.dart';

void main() {

  ServiceLocator().setup();

  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider(repository: ServiceLocator().authRepository)),
          ChangeNotifierProvider(create: (_) => AgendaProvider(repository: ServiceLocator().agendaRepository)),
          // ¡NUEVO PROVIDER!
          ChangeNotifierProvider(create: (_) => GroupProvider(repository: ServiceLocator().groupRepository)),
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

      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        fontFamily: 'Roboto',
      ),

      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}