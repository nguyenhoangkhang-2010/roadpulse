import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

/// Report categories as the API names them. Display names, icons and colors
/// live in design/report_style.dart.
enum ReportLabel {
  pothole,
  crack,
  flood,
  other;

  static ReportLabel parse(String value) =>
      ReportLabel.values.firstWhere((l) => l.name == value, orElse: () => ReportLabel.other);
}

class Report {
  Report({
    required this.id,
    required this.lat,
    required this.lng,
    required this.label,
    required this.createdAt,
    this.source = 'manual',
    this.confidence,
    this.note,
  });

  final int id;
  final double lat;
  final double lng;
  final ReportLabel label;
  final String source;
  final double? confidence;
  final String? note;
  final DateTime createdAt;

  factory Report.fromJson(Map<String, dynamic> json) => Report(
        id: json['id'] as int,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        label: ReportLabel.parse(json['label'] as String),
        source: json['source'] as String? ?? 'manual',
        confidence: (json['confidence'] as num?)?.toDouble(),
        note: json['note'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );
}

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? apiUrl;

  final http.Client _client;
  final String _baseUrl;

  Future<List<Report>> fetchReports() async {
    final res = await _client
        .get(Uri.parse('$_baseUrl/reports'))
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('API ${res.statusCode}');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as List<dynamic>;
    return data.map((e) => Report.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Report> createReport({
    required double lat,
    required double lng,
    required ReportLabel label,
    double? confidence,
    String source = 'manual',
    String? note,
  }) async {
    final res = await _client
        .post(
          Uri.parse('$_baseUrl/reports'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'lat': lat,
            'lng': lng,
            'label': label.name,
            'confidence': confidence,
            'source': source,
            'note': note,
          }),
        )
        .timeout(const Duration(seconds: 10));
    if (res.statusCode != 201) {
      throw Exception('API ${res.statusCode}: ${res.body}');
    }
    return Report.fromJson(jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
  }
}
