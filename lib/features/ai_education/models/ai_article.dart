class AiArticle {
  final String id;
  final String url;
  final String title;
  final String summary;
  final String? personalNotes;
  final DateTime dateAdded;
  final String topic;

  AiArticle({
    required this.id,
    required this.url,
    required this.title,
    this.summary = '',
    this.personalNotes,
    required this.dateAdded,
    required this.topic,
  });

  AiArticle copyWith({
    String? url,
    String? title,
    String? summary,
    String? personalNotes,
    String? topic,
  }) {
    return AiArticle(
      id: id,
      url: url ?? this.url,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      personalNotes: personalNotes ?? this.personalNotes,
      dateAdded: dateAdded,
      topic: topic ?? this.topic,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'url': url,
      'title': title,
      'summary': summary,
      'personalNotes': personalNotes,
      'dateAdded': dateAdded.toIso8601String(),
      'topic': topic,
    };
  }

  factory AiArticle.fromMap(Map<String, dynamic> map) {
    return AiArticle(
      id: map['id'] as String,
      url: map['url'] as String,
      title: map['title'] as String,
      summary: map['summary'] as String? ?? '',
      personalNotes: map['personalNotes'] as String?,
      dateAdded: DateTime.parse(map['dateAdded'] as String),
      topic: map['topic'] as String,
    );
  }
}
