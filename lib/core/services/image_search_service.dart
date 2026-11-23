import 'dart:convert';
import 'dart:developer' as developer;
import 'package:http/http.dart' as http;

class ImageResult {
  final String thumbUrl;      // picha ndogo ya kuonyesha kwenye orodha
  final String fullUrl;       // picha ya kuhifadhi
  final String photographer;  // jina la mpiga picha
  final String photographerUrl;
  final String downloadLocation; // kwa download tracking

  const ImageResult({
    required this.thumbUrl,
    required this.fullUrl,
    required this.photographer,
    required this.photographerUrl,
    required this.downloadLocation,
  });
}

class ImageSearchService {
  // Weka key wakati wa kurun:
  // flutter run --dart-define=UNSPLASH_KEY=funguo_yako
  static const _key = String.fromEnvironment('UNSPLASH_KEY');
  static const _utm = '?utm_source=falcon_business&utm_medium=referral';
  static const _headers = {
    'Authorization': 'Client-ID $_key',
    'Accept-Version': 'v1',
  };

  /// Inatafuta picha kulingana na jina la bidhaa.
  static Future<List<ImageResult>> searchImages(String query, {int count = 6}) async {
    final q = query.trim();
    if (q.isEmpty || _key.isEmpty) {
      if (_key.isEmpty) {
        developer.log('UNSPLASH_ERROR: API Key is missing. Use --dart-define=UNSPLASH_KEY=...');
      }
      return [];
    }

    final uri = Uri.https('api.unsplash.com', '/search/photos', {
      'query': q,
      'per_page': '$count',
      'orientation': 'squarish',
    });

    try {
      developer.log('UNSPLASH_SEARCH: "$q"');
      final res = await http.get(uri, headers: _headers)
          .timeout(const Duration(seconds: 10));

      if (res.statusCode != 200) {
        developer.log('UNSPLASH_ERROR ${res.statusCode}: ${res.body}');
        return [];
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final List results = data['results'] as List? ?? [];
      
      developer.log('UNSPLASH_SUCCESS: Found ${results.length} images');

      return results.map<ImageResult>((p) {
        final urls = p['urls'] as Map<String, dynamic>;
        final user = p['user'] as Map<String, dynamic>;
        final links = p['links'] as Map<String, dynamic>;
        final username = user['username'] as String? ?? '';
        
        return ImageResult(
          thumbUrl: urls['small'] as String,
          fullUrl: urls['regular'] as String,
          photographer: user['name'] as String? ?? 'Unsplash',
          photographerUrl: 'https://unsplash.com/@$username$_utm',
          downloadLocation: links['download_location'] as String,
        );
      }).toList();
    } catch (e) {
      developer.log('UNSPLASH_EXCEPTION: $e');
      return [];
    }
  }

  /// Ita hii mtumiaji akichagua picha (Unsplash inalihitaji hili).
  static Future<void> trackDownload(ImageResult r) async {
    try {
      await http.get(Uri.parse(r.downloadLocation), headers: _headers);
      developer.log('UNSPLASH_TRACK: Download tracked successfully');
    } catch (e) {
      developer.log('UNSPLASH_TRACK_ERROR: $e');
    }
  }
}
