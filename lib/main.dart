/// Punto de entrada de la aplicación.
/// Registra todos los ViewModels mediante MultiProvider para que estén
/// disponibles en todo el árbol de widgets.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/services/launcher_service.dart';
import 'presentation/viewmodels/contacts_viewmodel.dart';
import 'presentation/viewmodels/home_viewmodel.dart';
import 'presentation/viewmodels/navigation_viewmodel.dart';
import 'presentation/viewmodels/profile_viewmodel.dart';
import 'presentation/views/main_scaffold.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Instanciamos los servicios una sola vez y los pasamos a los ViewModels
    final launcherService = LauncherService();

    return MultiProvider(
      providers: [
        // ViewModel de navegación global (controla la pestaña activa)
        ChangeNotifierProvider(create: (_) => NavigationViewModel()),
        // ViewModel de la pantalla Inicio
        ChangeNotifierProvider(
          create: (_) => HomeViewModel(launcherService: launcherService),
        ),
        // ViewModel de la pantalla Contactos
        ChangeNotifierProvider(
          create: (_) => ContactsViewModel(
            launcherService: launcherService,
          ),
        ),
        // ViewModel de la pantalla Perfil
        ChangeNotifierProvider(
          create: (_) => ProfileViewModel(launcherService: launcherService),
        ),
      ],
      child: MaterialApp(
        title: 'Contactos MVVM',
        debugShowCheckedModeBanner: false,
        // Material 3 con esquema de color basado en índigo
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.light,
          ),
        ),
        home: const MainScaffold(),
      ),
    );
  }
}
