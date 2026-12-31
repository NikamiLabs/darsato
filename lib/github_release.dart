import 'dart:convert';

import 'package:http/http.dart' as http;

/// Returns the latest published release tag, or null when unavailable offline.
Future<String?> latestDarsatoRelease() async {
  try {
    final response = await http
        .get(
          Uri.parse(
            'https://api.github.com/repos/NikamiLabs/darsato/releases/latest',
          ),
          headers: {'Accept': 'application/vnd.github+json'},
        )
        .timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) return null;
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final tag = data['tag_name'] as String?;
    if (tag == null || tag.isEmpty) return null;
    return tag.startsWith('v') ? tag.substring(1) : tag;
  } catch (_) {
    return null;
  }
}
