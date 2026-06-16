// Pantalla de bienvenida (Inicio).
// Muestra tarjetas de acceso rápido funcionales:
//   - "Ver Contactos"  → navega a la pestaña Contactos (índice 1)
//   - "Llamada rápida" → diálogo para elegir entre los dos contactos
//   - "Enviar correo"  → abre directamente la app de correo (sin diálogo)
//   - "Mi Perfil"      → navega a la pestaña Perfil (índice 2)
//
// Es StatefulWidget para gestionar el listener del ViewModel de forma segura
// y evitar el error "_dependents.isEmpty: is not true" que ocurre cuando se
// llama a addPostFrameCallback dentro de build().
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/navigation_viewmodel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Contactos disponibles para la llamada rápida (sin el 0 local)
  static const List<Map<String, String>> _quickContacts = [
    {'name': 'M. A. Cordero', 'phone': '+593995941377'},
    {'name': 'R. X. Altamirano', 'phone': '+593962937930'},
  ];

  late HomeViewModel _vm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Obtenemos la referencia al ViewModel y añadimos el listener UNA sola vez.
    // didChangeDependencies se llama antes del primer build y cuando cambia
    // alguna dependencia (InheritedWidget), pero no en cada rebuild.
    _vm = context.read<HomeViewModel>();
    _vm.addListener(_onViewModelChanged);
  }

  @override
  void dispose() {
    // Limpiamos el listener al destruir el widget para evitar memory leaks.
    _vm.removeListener(_onViewModelChanged);
    super.dispose();
  }

  // Callback del listener: muestra el SnackBar solo cuando hay un error nuevo.
  void _onViewModelChanged() {
    if (!mounted) return;
    final error = _vm.errorMessage;
    if (error != null) {
      // Usamos addPostFrameCallback aquí (no en build) para garantizar
      // que el árbol de widgets ya esté listo antes de mostrar el SnackBar.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final colorScheme = Theme.of(context).colorScheme;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: colorScheme.error,
            action: SnackBarAction(
              label: 'Cerrar',
              textColor: colorScheme.onError,
              onPressed: _vm.clearError,
            ),
          ),
        );
        _vm.clearError();
      });
    }
  }

  // ── Diálogo: selecciona a quién llamar ──────────────────────────────────
  Future<void> _showCallDialog(HomeViewModel vm) async {
    final colorScheme = Theme.of(context).colorScheme;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Llamada rápida'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _quickContacts.map((c) {
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(Icons.call, color: colorScheme.primary, size: 20),
              ),
              title: Text(c['name']!),
              subtitle: Text(c['phone']!),
              onTap: () async {
                Navigator.pop(ctx);
                final error = await vm.call(c['phone']!);
                if (error != null && mounted) {
                  _showError(error);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  // ── Abre la app de correo directamente sin pedir destinatario ───────────
  Future<void> _openEmailApp(HomeViewModel vm) async {
    final error = await vm.openEmailApp();
    if (error != null && mounted) {
      _showError(error);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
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
    // context.watch para reconstruir la UI si cambia el estado del ViewModel
    final vm = context.watch<HomeViewModel>();
    final navVM = context.read<NavigationViewModel>();
    final colorScheme = Theme.of(context).colorScheme;

    // Acciones de cada tarjeta — indexadas igual que quickAccessItems
    final List<VoidCallback> actions = [
      () => navVM.navigateTo(1),      // Ver Contactos
      () => _showCallDialog(vm),      // Llamada rápida
      () => _openEmailApp(vm),        // Enviar correo (directo, sin diálogo)
      () => navVM.navigateTo(2),      // Mi Perfil
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _WelcomeBanner(colorScheme: colorScheme),
            const SizedBox(height: 24),

            Text(
              'Acceso rápido',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
            ),
            const SizedBox(height: 12),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: vm.quickAccessItems.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                // Ratio menor = tarjetas más altas → evita el BOTTOM OVERFLOW
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final item = vm.quickAccessItems[index];
                return _QuickAccessCard(
                  item: item,
                  onTap: actions[index],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Widgets privados de la Home
// ─────────────────────────────────────────────────────────────────────────────

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colorScheme.primary, colorScheme.secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withAlpha(76),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.waving_hand, color: colorScheme.onPrimary, size: 32),
          const SizedBox(height: 8),
          Text(
            '¡Bienvenido!',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Gestiona tus contactos, realiza llamadas\ny envía correos desde un solo lugar.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onPrimary.withAlpha(220),
                ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({required this.item, required this.onTap});
  final QuickAccessItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          // Padding reducido para que quepa el contenido sin overflow
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: item.color.withAlpha(30),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, color: item.color, size: 26),
              ),
              const SizedBox(height: 8),
              Text(
                item.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
