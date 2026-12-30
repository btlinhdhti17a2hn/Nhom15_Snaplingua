import 'api_service.dart';

class VocabularyService {
  static String get _base => '/api/users/${ApiService.currentUserId}/words';

  static Future<List<dynamic>> getDictionary() => ApiService.getWords();

  static Future<List<dynamic>> getTopics() async {
    final data = await ApiService.send('GET', '$_base/topics');
    return (data['items'] as List<dynamic>?) ?? const [];
  }

  static Future<Map<String, dynamic>> createTopic({
    required String name,
    required String icon,
  }) =>
      ApiService.send('POST', '$_base/topics', {
        'name': name,
        'icon': icon,
      });

  static Future<List<dynamic>> getMyWords({
    String? query,
    int? topicId,
  }) async {
    final params = <String, String>{};
    if (query != null && query.trim().isNotEmpty) {
      params['q'] = query.trim();
    }
    if (topicId != null) {
      params['topicId'] = '$topicId';
    }
    final uri = params.isEmpty
        ? _base
        : '$_base?${Uri(queryParameters: params).query}';
    final data = await ApiService.send('GET', uri);
    return (data['items'] as List<dynamic>?) ?? const [];
  }

  static Future<void> add(int wordId) =>
      ApiService.send('POST', '$_base/$wordId');

  static Future<void> addCustom({
    required String headword,
    required String meaningVi,
    int? topicId,
    String? ipa,
    String? exampleEn,
  }) =>
      ApiService.send('POST', '$_base/custom', {
        'headword': headword,
        'meaningVi': meaningVi,
        'topicId': ?topicId,
        if (ipa != null && ipa.isNotEmpty) 'ipa': ipa,
        if (exampleEn != null && exampleEn.isNotEmpty) 'exampleEn': exampleEn,
      });

  static Future<void> update({
    required int personalWordId,
    required String headword,
    required String meaningVi,
    String? ipa,
    String? exampleEn,
  }) =>
      ApiService.send('PUT', '$_base/$personalWordId', {
        'headword': headword,
        'meaningVi': meaningVi,
        'ipa': ?ipa,
        'exampleEn': ?exampleEn,
      });

  static Future<void> remove(int id) => ApiService.send('DELETE', '$_base/$id');
}