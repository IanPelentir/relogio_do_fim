class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String country;
  final String severity;
  final String url;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.country,
    required this.severity,
    required this.url,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    String deriveSeverity(String text) {
      final t = text.toLowerCase();
      if (t.contains('war') || t.contains('death') || t.contains('attack') || t.contains('bomb') || t.contains('kill')) return 'critical';
      if (t.contains('crisis') || t.contains('protest') || t.contains('wildfire') || t.contains('storm')) return 'high';
      if (t.contains('politics') || t.contains('tension') || t.contains('strike')) return 'moderate';
      return 'low';
    }

    final title = json['title'] ?? 'Unknown Article';
    final abstractText = json['abstract'] ?? '';
    final severity = deriveSeverity(title + ' ' + abstractText);

    DateTime eventDate = DateTime.now();
    if (json['published_date'] != null) {
      eventDate = DateTime.tryParse(json['published_date']) ?? DateTime.now();
    }

    String countryName = 'Global';
    if (json['geo_facet'] != null && json['geo_facet'] is List && json['geo_facet'].isNotEmpty) {
      countryName = json['geo_facet'][0];
    }

    final uri = json['url'] ?? '';

    return EventModel(
      id: uri.isNotEmpty ? uri : DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      description: abstractText,
      date: eventDate,
      country: countryName,
      severity: severity,
      url: uri,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'country': country,
      'severity': severity,
      'url': url,
    };
  }

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: DateTime.parse(map['date']),
      country: map['country'] ?? '',
      severity: map['severity'] ?? '',
      url: map['url'] ?? '',
    );
  }
}
