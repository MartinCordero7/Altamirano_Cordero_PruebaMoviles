/// Pantalla de Perfil del usuario.
/// Responsabilidad: mostrar los datos del usuario activo desde [ProfileViewModel]
/// y permitir acciones nativas (llamar, escribir correo) sin tocar servicios directamente.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/profile_viewmodel.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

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
    final vm = context.watch<ProfileViewModel>();
    final user = vm.currentUser;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        centerTitle: true,
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // --- Avatar y nombre ---
            _ProfileHeader(user: user, colorScheme: colorScheme),
            const SizedBox(height: 24),

            // --- Tarjeta de información ---
            _InfoCard(
              colorScheme: colorScheme,
              children: [
                _InfoRow(
                  icon: Icons.person,
                  label: 'Nombre completo',
                  value: user.name,
                  colorScheme: colorScheme,
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.work_outline,
                  label: 'Rol',
                  value: user.role,
                  colorScheme: colorScheme,
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Correo electrónico',
                  value: user.email,
                  colorScheme: colorScheme,
                ),
                const Divider(height: 1),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Teléfono',
                  value: user.phone,
                  colorScheme: colorScheme,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // --- Botones de acción ---
            Text(
              'Acciones',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: Tooltip(
                    message: 'Llamar a mi propio número',
                    child: FilledButton.icon(
                      onPressed: () async {
                        final error = await vm.callOwn();
                        if (error != null && context.mounted) {
                          _showError(context, error);
                        }
                      },
                      icon: const Icon(Icons.call),
                      label: const Text('Llamar'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Tooltip(
                    message: 'Enviar correo a mi dirección',
                    child: FilledButton.icon(
                      onPressed: () async {
                        final error = await vm.emailOwn();
                        if (error != null && context.mounted) {
                          _showError(context, error);
                        }
                      },
                      icon: const Icon(Icons.email),
                      label: const Text('Correo'),
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.secondary,
                        foregroundColor: colorScheme.onSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // --- Sección de estadísticas decorativas ---
            _StatsRow(colorScheme: colorScheme),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Widgets privados del perfil
// ---------------------------------------------------------------------------

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user, required this.colorScheme});
  final UserProfile user;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [colorScheme.primary, colorScheme.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withAlpha(80),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              user.avatarInitials,
              style: TextStyle(
                color: colorScheme.onPrimary,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          user.name,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          user.role,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.primary,
              ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.colorScheme, required this.children});
  final ColorScheme colorScheme;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: children),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.colorScheme,
  });
  final IconData icon;
  final String label;
  final String value;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final stats = [
      {'label': 'Contactos', 'value': '10', 'icon': Icons.contacts},
      {'label': 'Llamadas', 'value': '3', 'icon': Icons.call},
      {'label': 'Correos', 'value': '5', 'icon': Icons.email},
    ];

    return Row(
      children: stats.map((stat) {
        return Expanded(
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Icon(stat['icon'] as IconData,
                      color: colorScheme.primary, size: 24),
                  const SizedBox(height: 6),
                  Text(
                    stat['value'] as String,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                  ),
                  Text(
                    stat['label'] as String,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
