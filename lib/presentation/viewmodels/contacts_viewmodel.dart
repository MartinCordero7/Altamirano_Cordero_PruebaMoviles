// ViewModel de la pantalla Contactos.
// Responsabilidad: gestionar los estados loading / error / data
// con una lista de contactos hardcodeada y delegar acciones nativas a [LauncherService].
import 'package:flutter/material.dart';

import '../../core/services/launcher_service.dart';
import '../../data/models/contact_model.dart';

class ContactsViewModel extends ChangeNotifier {
  final LauncherService _launcherService;

  ContactsViewModel({
    required LauncherService launcherService,
  }) : _launcherService = launcherService;

  // --- Estado reactivo expuesto a la Vista ---

  bool _isLoading = false;
  String? _errorMessage;
  List<ContactModel> _contacts = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ContactModel> get contacts => List.unmodifiable(_contacts);

  /// Limpia el mensaje de error actual.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Contactos registrados localmente
  static final List<ContactModel> _hardcodedContacts = [
    const ContactModel(
      id: 1,
      name: 'M. A. Cordero',
      email: 'macordero1@espe.edu.ec',
      phone: '+593 99 594 1377',
    ),
    const ContactModel(
      id: 2,
      name: 'R. X. Altamirano',
      email: 'rxaltamirano@espe.edu.ec',
      phone: '+593 96 293 7930',
    ),
  ];

  /// Carga la lista de contactos (hardcodeada).
  /// Mantiene la firma asíncrona para compatibilidad con la vista.
  Future<void> fetchContacts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Pequeña espera simulada para mostrar el indicador de carga
    await Future<void>.delayed(const Duration(milliseconds: 300));

    _contacts = List.of(_hardcodedContacts);
    _isLoading = false;
    notifyListeners();
  }

  /// Inicia una llamada al teléfono del contacto dado.
  /// Devuelve un mensaje de error si falla, o null si tiene éxito.
  Future<String?> callContact(String phone) async {
    return _launcherService.makeCall(phone);
  }

  /// Abre el cliente de correo para el email del contacto dado.
  /// Devuelve un mensaje de error si falla, o null si tiene éxito.
  Future<String?> emailContact(
    String email, {
    String? subject,
    String? body,
  }) async {
    return _launcherService.sendEmail(email, subject: subject, body: body);
  }
}
