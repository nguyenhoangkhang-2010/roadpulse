import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:roadpulse/api.dart';
import 'package:roadpulse/main.dart';
import 'package:roadpulse/screens/map_screen.dart';

void main() {
  testWidgets('returning to the capture tab fades the map layer out', (tester) async {
    final api = ApiClient(
      client: MockClient((_) async => http.Response('[]', 200)),
      baseUrl: 'http://test',
    );
    await tester.pumpWidget(RoadPulseApp(api: api));
    await tester.pump();

    // The rendered opacity of the map tab's layer, not just its target value.
    double mapLayerOpacity() => tester
        .renderObject<RenderAnimatedOpacity>(
          find.ancestor(of: find.byType(MapScreen), matching: find.byType(AnimatedOpacity)).first,
        )
        .opacity
        .value;

    Future<void> openTab(String label) async {
      await tester.tap(find.text(label));
      await tester.pump(); // starts the cross-fade
      await tester.pump(const Duration(milliseconds: 600)); // lets it finish
    }

    await openTab('Bản đồ');
    expect(mapLayerOpacity(), 1);

    await openTab('Ghi nhận');
    expect(mapLayerOpacity(), 0, reason: 'the map must not stay on top of the camera');
  });
}
