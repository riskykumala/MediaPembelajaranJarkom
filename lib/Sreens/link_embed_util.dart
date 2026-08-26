/// Mengubah link Google Drive / Docs / Sheets / Slides ke format
/// yang bisa ditampilkan langsung di iframe/webview (bentuk /preview).
///
/// Mendukung pola-pola umum, contoh:
/// - https://drive.google.com/file/d/FILE_ID/view?usp=sharing
/// - https://drive.google.com/open?id=FILE_ID
/// - https://drive.google.com/uc?id=FILE_ID&export=download
/// - https://docs.google.com/document/d/FILE_ID/edit
/// - https://docs.google.com/spreadsheets/d/FILE_ID/edit
/// - https://docs.google.com/presentation/d/FILE_ID/edit
///
/// Jika link bukan dari domain Google Drive/Docs, url dikembalikan apa adanya.
String convertToEmbedUrl(String rawUrl) {
  if (rawUrl.isEmpty) return rawUrl;

  final url = rawUrl.trim();

  try {
    final uri = Uri.parse(url);
    final host = uri.host;

    // --- docs.google.com (Documents / Spreadsheets / Presentation) ---
    if (host.contains('docs.google.com')) {
      // Pola: /document/d/FILE_ID/... atau /spreadsheets/d/FILE_ID/...
      final match = RegExp(r'/(document|spreadsheets|presentation)/d/([^/]+)')
          .firstMatch(uri.path);
      if (match != null) {
        final type = match.group(1);
        final fileId = match.group(2);
        if (type == 'presentation') {
          // Slides pakai /embed, bukan /preview
          return 'https://docs.google.com/presentation/d/$fileId/embed';
        }
        return 'https://docs.google.com/$type/d/$fileId/preview';
      }
      return url;
    }

    // --- drive.google.com ---
    if (host.contains('drive.google.com')) {
      String? fileId;

      // Pola: /file/d/FILE_ID/view atau /file/d/FILE_ID/edit
      final fileMatch = RegExp(r'/file/d/([^/]+)').firstMatch(uri.path);
      if (fileMatch != null) {
        fileId = fileMatch.group(1);
      }

      // Pola: ?id=FILE_ID (dipakai di /open atau /uc)
      fileId ??= uri.queryParameters['id'];

      if (fileId != null && fileId.isNotEmpty) {
        return 'https://drive.google.com/file/d/$fileId/preview';
      }

      return url;
    }

    // --- YouTube (opsional, sering juga dipakai sebagai materi) ---
    if (host.contains('youtube.com') || host.contains('youtu.be')) {
      String? videoId;
      if (host.contains('youtu.be')) {
        videoId = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
      } else {
        videoId = uri.queryParameters['v'];
      }
      if (videoId != null && videoId.isNotEmpty) {
        return 'https://www.youtube.com/embed/$videoId';
      }
      return url;
    }

    // Bukan link Google/YouTube yang dikenali, kembalikan apa adanya
    return url;
  } catch (_) {
    // Kalau gagal parse, kembalikan url asli supaya tidak crash
    return url;
  }
}