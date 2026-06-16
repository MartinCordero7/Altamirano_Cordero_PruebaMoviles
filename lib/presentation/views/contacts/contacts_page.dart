/// Pantalla de Contactos.
/// Responsabilidad: escuchar el estado del [ContactsViewModel] y mostrar
/// la lista, el indicador de carga o el mensaje de error según corresponda.
/// Nunca llama servicios directamente — todo pasa por el ViewModel.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/contacts_viewmodel.dart';
import 'contact_card.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  @override
  void initState() {
    super.initState();
    // Carga inicial: usamos addPostFrameCallback para no llamar a
    // notifyListeners() durante el build del árbol.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactsViewModel>().fetchContacts();
    });
  }

  /// Muestra un diálogo de confirmación antes de abrir el correo.
  Future<void> _confirmAndEmail(
    BuildContext context,
    ContactsViewModel vm,
    String email,
    String name,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Enviar correo'),
        content: Text('¿Deseas abrir tu cliente de correo para escribirle a $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final error = await vm.emailContact(
        email,
        subject: 'Hola, $name',
        body: 'Te escribo desde la app de contactos.',
      );
      if (error != null && context.mounted) {
        _showError(context, error);
      }
    }
  }

  void _showError(BuildContext context, String message) {
    final colorScheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: colorScheme.error,
        action: SnackBarAction(
          label: 'OK',
          textColor: colorScheme.onError,
          onPressed: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ContactsViewModel>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contactos'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        actions: [
          // Botón manual de recarga
          Tooltip(
            message: 'Recargar contactos',
            child: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: vm.isLoading ? null : () => vm.fetchContacts(),
            ),
          ),
        ],
      ),
      body: _buildBody(context, vm),
    );
  }

  Widget _buildBody(BuildContext context, ContactsViewModel vm) {
    final colorScheme = Theme.of(context).colorScheme;

    // --- Estado: cargando ---
    if (vm.isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando contactos...'),
          ],
        ),
      );
    }

    // --- Estado: error ---
    if (vm.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_off, size: 64, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Error al cargar contactos',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                vm.errorMessage!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => vm.fetchContacts(),
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // --- Estado: sin datos ---
    if (vm.contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.contacts, size: 64, color: colorScheme.outlineVariant),
            const SizedBox(height: 16),
            const Text('No hay contactos disponibles.'),
          ],
        ),
      );
    }

    // --- Estado: datos cargados ---
    return RefreshIndicator(
      onRefresh: () => vm.fetchContacts(),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: vm.contacts.length,
        itemBuilder: (context, index) {
          final contact = vm.contacts[index];
          return ContactCard(
            contact: contact,
            onCall: () async {
              final error = await vm.callContact(contact.phone);
              if (error != null && context.mounted) {
                _showError(context, error);
              }
            },
            onEmail: () => _confirmAndEmail(
              context,
              vm,
              contact.email,
              contact.name,
            ),
          );
        },
      ),
    );
  }
}
