import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roadpulse/api.dart';

void main() {
  test('fetchReports parses the API response', () async {
    final client = MockClient((request) async {
      expect(request.url.path, '/reports');
      return http.Response.bytes(
        utf8.encode(
          jsonEncode([
            {
              'id': 1,
              'lat': 10.7769,
              'lng': 106.7009,
              'label': 'pothole',
              'confidence': 0.91,
              'source': 'detector',
              'note': null,
              'created_at': '2026-12-12T08:00:00Z',
            },
          ]),
        ),
        200,
      );
    });

    final reports = await ApiClient(client: client, baseUrl: 'http://test').fetchReports();

    expect(reports, hasLength(1));
    expect(reports.first.label, ReportLabel.pothole);
    expect(reports.first.confidence, 0.91);
  });

  test('createReport sends the label name and expects 201', () async {
    final client = MockClient((request) async {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['label'], 'flood');
      return http.Response(
        jsonEncode({...body, 'id': 7, 'created_at': '2026-12-12T08:00:00Z'}),
        201,
      );
    });

    final report = await ApiClient(
      client: client,
      baseUrl: 'http://test',
    ).createReport(lat: 10.8, lng: 106.6, label: ReportLabel.flood);

    expect(report.id, 7);
    expect(report.label, ReportLabel.flood);
  });
}
