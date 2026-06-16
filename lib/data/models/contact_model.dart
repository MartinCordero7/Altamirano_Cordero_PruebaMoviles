/// Modelo de datos que representa un contacto de la API.
/// Contiene la lógica de deserialización JSON → objeto Dart.
class ContactModel {
  final int id;
  final String name;
  final String email;
  final String phone;

  const ContactModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
  });

  /// Constructor de fábrica: mapea un mapa JSON a un [ContactModel].
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? 'Sin nombre',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
    );
  }

  /// Convierte el objeto a JSON (útil para debugging o caché local).
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
      };

  @override
  String toString() => 'ContactModel(id: $id, name: $name, email: $email)';
}
