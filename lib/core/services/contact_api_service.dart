/// Servicio que consume el endpoint REST de JSONPlaceholder.
/// Responsabilidad: realizar la petición HTTP y mapear la respuesta JSON
/// a una lista de objetos [ContactModel].
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../data/models/contact_model.dart';

class ContactApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';

  /// Obtiene la lista de usuarios desde la API y la convierte a [ContactModel].
  /// Lanza una excepción con mensaje descriptivo si ocurre algún error.
  Future<List<ContactModel>> fetchContacts() async {
    final uri = Uri.parse('$_baseUrl/users');

    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('La solicitud tardó demasiado (timeout).'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = jsonDecode(response.body);
        return jsonList.map((json) => ContactModel.fromJson(json)).toList();
      } else {
        throw Exception(
          'Error del servidor: HTTP ${response.statusCode}',
        );
      }
    } on Exception {
      rethrow; // Propagamos para que el ViewModel lo capture
    } catch (e) {
      throw Exception('Error inesperado al cargar contactos: $e');
    }
  }
}
