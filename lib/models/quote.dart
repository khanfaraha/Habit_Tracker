class Quote {
  final String id;
  final String content;
  final String author;

  Quote({required this.id, required this.content, required this.author});

  factory Quote.fromJson(Map<String, dynamic> j) => Quote(
    id: (j['_id']?.toString() ??
        j['id']?.toString() ??
        j['content']?.hashCode.toString() ??
        ''), // fallback ensures non-null
    content: (j['content'] ?? j['q'] ?? '').toString(),
    author: (j['author'] ?? j['a'] ?? 'Unknown').toString(),
  );

  Map<String, dynamic> toMap() =>
      {'id': id, 'content': content, 'author': author};
}
