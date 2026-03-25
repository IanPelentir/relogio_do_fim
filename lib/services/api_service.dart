import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_model.dart';

class ApiService {
  static const String baseUrl =
      'https://api.nytimes.com/svc/topstories/v2/world.json';
  // ATENÇÃO: Substitua a string abaixo pela sua API Key real do NYT (https://developer.nytimes.com)
  static const String apiKey =
      'otseLCf17BWAzJMRW8wl8BWJ9TA0WtPdwnlcAGMvT6scpLsK';

  Future<List<EventModel>> fetchEvents({int limit = 50}) async {
    final url = Uri.parse('$baseUrl?api-key=$apiKey');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List eventsJson = data['results'] ?? [];
        return eventsJson
            .take(limit)
            .map((json) => EventModel.fromJson(json))
            .toList();
      } else {
        throw Exception(
          'Failed to load events. Status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching API events: $e');
    }
  }
}
