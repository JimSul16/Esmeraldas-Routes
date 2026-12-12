import 'package:url_launcher/url_launcher.dart';

/// Abre indicaciones en la app de mapas instalada (Google Maps u otra).
class RutasExternasService {
  Future<bool> comoLlegar(double lat, double lng) async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '$lat,$lng',
    });
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
