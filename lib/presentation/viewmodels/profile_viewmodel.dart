/// ViewModel de la pantalla Perfil.
/// Responsabilidad: exponer los datos del usuario simulado y delegar
/// las acciones nativas (llamada, correo) al LauncherService.
import 'package:flutter/material.dart';

import '../../core/services/launcher_service.dart';

/// Modelo simple para el perfil del usuario local.
class UserProfile {
  final String name;
  final String email;
  final String phone;
  final String role;
  final String avatarInitials;

  const UserProfile({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.avatarInitials,
  });
}

class ProfileViewModel extends ChangeNotifier {
  final LauncherService _launcherService;

  ProfileViewModel({required LauncherService launcherService})
      : _launcherService = launcherService;

  // --- Estado ---

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Datos simulados del usuario activo.
  UserProfile get currentUser => const UserProfile(
        name: 'Alejandro Altamirano',
        email: 'alejandro@example.com',
        phone: '+593987654321',
        role: 'Desarrollador Flutter',
        avatarInitials: 'AA',
      );

  /// Llama al número de teléfono del perfil propio.
  Future<String?> callOwn() async {
    return _launcherService.makeCall(currentUser.phone);
  }

  /// Abre el correo hacia la dirección del perfil propio.
  Future<String?> emailOwn() async {
    return _launcherService.sendEmail(
      currentUser.email,
      subject: 'Hola desde la app',
      body: 'Mensaje de prueba enviado desde la aplicación Flutter.',
    );
  }
}
