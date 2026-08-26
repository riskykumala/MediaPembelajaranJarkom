import 'package:url_launcher/url_launcher.dart';

class UrlLauncherHelper {
  /// Fungsi untuk membuka URL eksternal (YouTube, Website, dll)
  static Future<void> openUrl(String url) async {
    final Uri uri = Uri.parse(url);

    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Tidak bisa membuka URL: $url');
    }
  }
}
