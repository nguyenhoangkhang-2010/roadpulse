import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api.dart';
import 'design/glass.dart';
import 'design/theme.dart';
import 'design/tokens.dart';
import 'screens/map_screen.dart';
import 'screens/report_screen.dart';
import 'widgets/glass_tab_bar.dart';

void main() {
  runApp(RoadPulseApp(api: ApiClient()));
}

class RoadPulseApp extends StatelessWidget {
  const RoadPulseApp({super.key, required this.api});

  final ApiClient api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RoadPulse',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: HomePage(api: api),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.api});

  final ApiClient api;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _tabs = [
    GlassTab(
      label: 'Ghi nhận',
      icon: Icons.photo_camera_outlined,
      selectedIcon: Icons.photo_camera_rounded,
    ),
    GlassTab(label: 'Bản đồ', icon: Icons.map_outlined, selectedIcon: Icons.map_rounded),
  ];

  int _tab = 0;
  final _mapRefresh = ValueNotifier<int>(0);

  @override
  void dispose() {
    _mapRefresh.dispose();
    super.dispose();
  }

  void _select(int index) {
    setState(() => _tab = index);
    // Reload the map each time it is opened, so new reports show up.
    if (index == 1) _mapRefresh.value++;
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final overCamera = _tab == 0;
    final overlay = (overCamera || dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Colors.transparent);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay,
      child: Scaffold(
        body: Stack(
          children: [
            _TabLayer(
              active: _tab == 0,
              child: ReportScreen(
                api: widget.api,
                active: _tab == 0,
                onSent: () => _mapRefresh.value++,
              ),
            ),
            _TabLayer(
              active: _tab == 1,
              child: MapScreen(api: widget.api, refresh: _mapRefresh, onCapture: () => _select(0)),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + Space.sm,
              child: Center(
                child: GlassTabBar(
                  tabs: _tabs,
                  index: _tab,
                  onChanged: _select,
                  tone: overCamera ? GlassTone.dark : GlassTone.adaptive,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Keeps both tabs alive (camera, map position) and cross-fades between them.
class _TabLayer extends StatelessWidget {
  const _TabLayer({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.of(context, Motion.standard);
    return IgnorePointer(
      ignoring: !active,
      child: ExcludeSemantics(
        excluding: !active,
        // The fade must sit outside TickerMode: a muted ticker would freeze the
        // fade-out and leave the old tab covering the new one.
        child: AnimatedOpacity(
          opacity: active ? 1 : 0,
          duration: duration,
          curve: Motion.curve,
          child: AnimatedScale(
            scale: active ? 1 : 0.985,
            duration: duration,
            curve: Motion.curve,
            child: TickerMode(enabled: active, child: child),
          ),
        ),
      ),
    );
  }
}
