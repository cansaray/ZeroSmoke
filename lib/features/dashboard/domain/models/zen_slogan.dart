import '../../../../core/models/quote.dart';

class ZenSlogan {
  final int id;
  final String prefix;
  final String highlight;

  const ZenSlogan({
    required this.id,
    required this.prefix,
    required this.highlight,
  });

  factory ZenSlogan.fromJson(Map<String, dynamic> json) {
    return ZenSlogan(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      prefix: (json['prefix'] ?? '') as String,
      highlight: (json['highlight'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'prefix': prefix,
      'highlight': highlight,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZenSlogan &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ZenSlogan{id: $id, prefix: $prefix, highlight: $highlight}';
  }
}

class ZenContent {
  final Quote quote;
  final ZenSlogan slogan;

  const ZenContent({
    required this.quote,
    required this.slogan,
  });
}
