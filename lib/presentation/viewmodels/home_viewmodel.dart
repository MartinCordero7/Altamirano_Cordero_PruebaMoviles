/// ViewModel de la pantalla Inicio.
/// Responsabilidad: exponer el estado de la pantalla de bienvenida
/// y delegar acciones de navegación rápida al LauncherService.
import 'package:flutter/material.dart';

import '../../core/services/launcher_service.dart';

class HomeViewModel extends ChangeNotifier {
  final LauncherService _launcherService;

  HomeViewModel({required LauncherService launcherService})
      : _launcherService = launcherService;

  // --- Estado de la pantalla ---

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Alias para que el setter sea válido (evita lint prefer_final_fields)
  // ignore: prefer_final_fields

  /// Limpia el mensaje de error (útil al cerrar un SnackBar).
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Inicia una llamada al número dado.
  /// Devuelve un mensaje de error si falla, o null si tiene éxito.
  Future<String?> call(String phone) async {
    return _launcherService.makeCall(phone);
  }

  /// Abre el cliente de correo con [email] como destinatario.
  /// Devuelve un mensaje de error si falla, o null si tiene éxito.
  Future<String?> sendEmail(String email, {String? subject, String? body}) async {
    return _launcherService.sendEmail(email, subject: subject, body: body);
  }

  /// Abre directamente la aplicación de correo sin destinatario.
  Future<String?> openEmailApp() async {
    return _launcherService.openEmailApp();
  }

  /// Lista de tarjetas de acceso rápido para la pantalla Inicio.
  List<QuickAccessItem> get quickAccessItems => const [
        QuickAccessItem(
          icon: Icons.contacts_outlined,
          label: 'Ver Contactos',
          subtitle: 'Lista completa desde API',
          color: Colors.indigo,
        ),
        QuickAccessItem(
          icon: Icons.call_outlined,
          label: 'Llamada rápida',
          subtitle: 'Llama a un contacto',
          color: Colors.green,
        ),
        QuickAccessItem(
          icon: Icons.email_outlined,
          label: 'Enviar correo',
          subtitle: 'Abre tu cliente de email',
          color: Colors.orange,
        ),
        QuickAccessItem(
          icon: Icons.person_outline,
          label: 'Mi Perfil',
          subtitle: 'Gestiona tu información',
          color: Colors.purple,
        ),
      ];
}

/// Modelo de datos para los elementos de acceso rápido de la Home.
class QuickAccessItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;

  const QuickAccessItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
  });
}
