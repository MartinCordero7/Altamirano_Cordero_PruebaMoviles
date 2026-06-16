/// Widget reutilizable que representa la tarjeta de un contacto individual.
/// Responsabilidad: renderizar los datos del contacto y notificar al padre
/// cuando el usuario presiona los botones de llamada o correo.
import 'package:flutter/material.dart';

import '../../../data/models/contact_model.dart';

class ContactCard extends StatelessWidget {
  /// Datos del contacto a mostrar.
  final ContactModel contact;

  /// Callback invocado al presionar el botón de llamada.
  final VoidCallback onCall;

  /// Callback invocado al presionar el botón de correo.
  final VoidCallback onEmail;

  const ContactCard({
    super.key,
    required this.contact,
    required this.onCall,
    required this.onEmail,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final initials = _getInitials(contact.name);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // --- Avatar con iniciales ---
            CircleAvatar(
              radius: 28,
              backgroundColor: colorScheme.primaryContainer,
              child: Text(
                initials,
                style: TextStyle(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const SizedBox(width: 12),

            // --- Información del contacto ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contact.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  if (contact.email.isNotEmpty)
                    Row(
                      children: [
                        Icon(Icons.email_outlined,
                            size: 14, color: colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            contact.email,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    )
                  else
                    Text(
                      'Sin correo electrónico',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.outlineVariant,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined,
                          size: 14, color: colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          contact.phone,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // --- Botones de acción ---
            Column(
              children: [
                Tooltip(
                  message: 'Llamar a ${contact.name}',
                  child: IconButton(
                    icon: Icon(Icons.call, color: colorScheme.primary),
                    onPressed: onCall,
                    style: IconButton.styleFrom(
                      backgroundColor: colorScheme.primaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Tooltip(
                  message: contact.email.isNotEmpty
                      ? 'Enviar correo a ${contact.name}'
                      : 'Este contacto no tiene correo',
                  child: IconButton(
                    icon: Icon(
                      Icons.email,
                      color: contact.email.isNotEmpty
                          ? colorScheme.secondary
                          : colorScheme.outlineVariant,
                    ),
                    // Deshabilitar si no hay email
                    onPressed: contact.email.isNotEmpty ? onEmail : null,
                    style: IconButton.styleFrom(
                      backgroundColor: contact.email.isNotEmpty
                          ? colorScheme.secondaryContainer
                          : colorScheme.surfaceContainerHighest,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Extrae las dos primeras iniciales del nombre completo.
  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }
}
