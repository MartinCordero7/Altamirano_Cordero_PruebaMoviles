// Scaffold principal de la aplicación.
// Responsabilidad: escuchar el índice del [NavigationViewModel] y renderizar
// la página activa. También actualiza el ViewModel al tocar el NavigationBar.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/navigation_viewmodel.dart';
import 'contacts/contacts_page.dart';
import 'home/home_page.dart';
import 'profile/profile_page.dart';

class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key});

  /// Lista de páginas indexadas por posición en el NavigationBar.
  static const List<Widget> _pages = [
    HomePage(),
    ContactsPage(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    final navVM = context.watch<NavigationViewModel>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        // IndexedStack mantiene el estado de cada pestaña al cambiar
        index: navVM.currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navVM.currentIndex,
        onDestinationSelected: (index) {
          // Delegamos el cambio de pestaña al ViewModel
          context.read<NavigationViewModel>().navigateTo(index);
        },
        indicatorColor: colorScheme.primaryContainer,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.contacts_outlined),
            selectedIcon: Icon(Icons.contacts),
            label: 'Contactos',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
