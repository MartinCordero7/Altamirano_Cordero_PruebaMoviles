/// Servicio que abstrae todas las interacciones con url_launcher.
/// Responsabilidad: abrir URLs nativas (tel://, mailto://) y devolver
/// el resultado de la operación para que el ViewModel decida qué mostrar.
import 'package:url_launcher/url_launcher.dart';

class LauncherService {
  /// Intenta realizar una llamada telefónica al [phone] proporcionado.
  /// Devuelve un mensaje de error en caso de fallo, o null si todo va bien.
  Future<String?> makeCall(String phone) async {
    // Sanitizamos el número: eliminamos espacios y guiones
    final sanitized = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    if (sanitized.isEmpty) {
      return 'El número de teléfono está vacío.';
    }

    final uri = Uri(scheme: 'tel', path: sanitized);

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        return 'Este dispositivo no soporta llamadas telefónicas.';
      }
      final launched = await launchUrl(uri);
      if (!launched) {
        return 'No se pudo iniciar la llamada.';
      }
      return null; // éxito
    } catch (e) {
      return 'Error al intentar llamar: $e';
    }
  }

  /// Abre el cliente de correo con [email] como destinatario.
  /// Opcionalmente recibe [subject] y [body] para prellenar el mensaje.
  /// Devuelve un mensaje de error en caso de fallo, o null si todo va bien.
  Future<String?> sendEmail(
    String email, {
    String? subject,
    String? body,
  }) async {
    if (email.isEmpty || !email.contains('@')) {
      return 'La dirección de correo no es válida.';
    }

    final params = <String, String>{};
    if (subject != null && subject.isNotEmpty) params['subject'] = subject;
    if (body != null && body.isNotEmpty) params['body'] = body;

    final queryParts = params.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');

    final uriString = 'mailto:$email${queryParts.isNotEmpty ? '?$queryParts' : ''}';
    final uri = Uri.parse(uriString);

    try {
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        return 'No se encontró ninguna aplicación de correo instalada.';
      }
      final launched = await launchUrl(uri);
      if (!launched) {
        return 'No se pudo abrir el cliente de correo.';
      }
      return null; // éxito
    } catch (e) {
      return 'Error al abrir el correo: $e';
    }
  }

  /// Abre directamente la aplicación de correo sin destinatario.
  /// Útil para acceso rápido cuando no se tiene una dirección destino.
  Future<String?> openEmailApp() async {
    final uri = Uri.parse('mailto:');
    try {
      final canLaunch = await canLaunchUrl(uri);
      if (!canLaunch) {
        return 'No se encontró ninguna aplicación de correo instalada.';
      }
      final launched = await launchUrl(uri);
      if (!launched) {
        return 'No se pudo abrir el cliente de correo.';
      }
      return null; // éxito
    } catch (e) {
      return 'Error al abrir el correo: $e';
    }
  }
}
