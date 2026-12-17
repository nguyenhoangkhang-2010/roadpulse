import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../api.dart';
import '../design/colors.dart';
import '../design/components.dart';
import '../design/glass.dart';
import '../design/pressable.dart';
import '../design/report_style.dart';
import '../design/tokens.dart';
import 'report_detail_sheet.dart';

// OpenStreetMap standard tiles: fine for development under the OSM tile usage
// policy. A public launch needs a tile provider plan (MapTiler, Stadia, CARTO…).
const _tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.api, this.refresh, this.onCapture});

  final ApiClient api;

  /// Reloads reports whenever it fires (tab opened, report sent).
  final Listenable? refresh;

  /// Switches to the capture tab (used by the empty state).
  final VoidCallback? onCapture;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  // Default view: Ho Chi Minh City.
  static const _center = LatLng(10.7769, 106.7009);

  final _map = MapController();
  bool _mapReady = false;
  bool _fitted = false;

  List<Report> _reports = [];
  final Set<ReportLabel> _hidden = {};
  String? _error;
  bool _loading = true;
  int? _selectedId;

  @override
  void initState() {
    super.initState();
    widget.refresh?.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.refresh?.removeListener(_load);
    _map.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final reports = await widget.api.fetchReports();
      if (!mounted) return;
      setState(() {
        _reports = reports;
        _error = null;
      });
      if (!_fitted) _fitAll();
    } catch (_) {
      if (mounted) setState(() => _error = 'Không kết nối được máy chủ');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Report> get _visible => _reports.where((r) => !_hidden.contains(r.label)).toList();

  void _fitAll() {
    final points = _visible.map((r) => LatLng(r.lat, r.lng)).toList();
    if (!_mapReady || points.isEmpty) return;
    final h = MediaQuery.sizeOf(context).height;
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: points,
        maxZoom: 16,
        padding: EdgeInsets.fromLTRB(56, MediaQuery.paddingOf(context).top + 80, 56, h * 0.42),
      ),
    );
    _fitted = true;
  }

  /// Glides the camera to [dest] instead of jumping.
  void _flyTo(LatLng dest, double zoom) {
    final from = _map.camera;
    final controller = AnimationController(
      vsync: this,
      duration: Motion.of(context, Motion.emphasized),
    );
    final t = CurvedAnimation(parent: controller, curve: Motion.curve);
    final lat = Tween(begin: from.center.latitude, end: dest.latitude);
    final lng = Tween(begin: from.center.longitude, end: dest.longitude);
    final z = Tween(begin: from.zoom, end: zoom);
    // Keep the pin in the upper part of the screen, clear of the detail sheet.
    final offset = Offset(0, -MediaQuery.sizeOf(context).height * 0.18);
    controller
      ..addListener(
        () => _map.move(LatLng(lat.evaluate(t), lng.evaluate(t)), z.evaluate(t), offset: offset),
      )
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) controller.dispose();
      })
      ..forward();
  }

  Future<void> _open(Report r) async {
    setState(() => _selectedId = r.id);
    if (_mapReady) _flyTo(LatLng(r.lat, r.lng), math.max(_map.camera.zoom, 16));
    await showReportDetail(context, r);
    if (mounted) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final safe = MediaQuery.paddingOf(context);
    final visible = _visible;

    return LayoutBuilder(
      builder: (context, constraints) {
        final h = constraints.maxHeight;
        final bottomInset = safe.bottom + kTabBarClearance;
        // Collapsed sheet shows its grabber, title and filters above the tab bar.
        final minSize = ((140 + bottomInset) / h).clamp(0.12, 0.5);
        final initialSize = math.max(minSize, 0.48);

        return Stack(
          children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _center,
                initialZoom: 13,
                backgroundColor: context.rp.background,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
                ),
                onMapReady: () {
                  _mapReady = true;
                  if (!_fitted) _fitAll();
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: _tiles,
                  userAgentPackageName: 'com.roadpulse.roadpulse',
                  // Recolors the light tiles into a night map in dark mode.
                  tileBuilder: dark ? darkModeTileBuilder : null,
                ),
                MarkerLayer(
                  markers: [
                    for (final r in visible)
                      Marker(
                        point: LatLng(r.lat, r.lng),
                        width: 52,
                        height: 52,
                        child: _Pin(
                          report: r,
                          selected: r.id == _selectedId,
                          onTap: () => _open(r),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            // Map toolbar
            Positioned(
              top: safe.top + Space.xs,
              right: Space.md,
              child: Column(
                children: [
                  GlassIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'Tải lại',
                    busy: _loading,
                    onPressed: _loading ? null : _load,
                  ),
                  const SizedBox(height: Space.xs),
                  GlassIconButton(
                    icon: Icons.zoom_out_map_rounded,
                    tooltip: 'Xem tất cả báo cáo',
                    onPressed: visible.isEmpty ? null : _fitAll,
                  ),
                ],
              ),
            ),
            Positioned(
              top: safe.top + Space.xs,
              left: Space.md,
              child: Glass(
                padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 5),
                child: Text(
                  '© OpenStreetMap',
                  style: RPText.caption.copyWith(color: context.rp.labelSecondary, fontSize: 11),
                ),
              ),
            ),
            DraggableScrollableSheet(
              minChildSize: minSize,
              initialChildSize: initialSize,
              maxChildSize: 0.86,
              snap: true,
              snapSizes: initialSize > minSize + 0.02 ? [initialSize] : null,
              builder: (context, scroll) => _ReportsSheet(
                scroll: scroll,
                reports: _reports,
                visible: visible,
                hidden: _hidden,
                loading: _loading,
                error: _error,
                selectedId: _selectedId,
                bottomInset: bottomInset,
                onToggle: (l) {
                  selectionHaptic();
                  setState(() => _hidden.contains(l) ? _hidden.remove(l) : _hidden.add(l));
                },
                onOpen: _open,
                onRetry: _load,
                onCapture: widget.onCapture,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.report, required this.selected, required this.onTap});

  final Report report;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Saturated hues read on both the light and the dark basemap.
    final color = report.label.color(RPColors.light);
    final duration = Motion.of(context, Motion.standard);
    return Pressable(
      onPressed: onTap,
      pressedScale: 0.85,
      semanticLabel: '${report.label.title}, ${timeAgo(report.createdAt)}',
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedContainer(
            duration: duration,
            curve: Motion.curve,
            width: selected ? 50 : 30,
            height: selected ? 50 : 30,
            decoration: BoxDecoration(
              color: color.withValues(alpha: selected ? 0.28 : 0),
              shape: BoxShape.circle,
            ),
          ),
          AnimatedScale(
            scale: selected ? 1.15 : 1,
            duration: duration,
            curve: Motion.curve,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: const [
                  BoxShadow(color: Color(0x4D000000), blurRadius: 8, offset: Offset(0, 3)),
                ],
              ),
              child: Icon(report.label.icon, size: 15, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

/// Solid draggable sheet holding the report list: content, so not glass.
class _ReportsSheet extends StatelessWidget {
  const _ReportsSheet({
    required this.scroll,
    required this.reports,
    required this.visible,
    required this.hidden,
    required this.loading,
    required this.error,
    required this.selectedId,
    required this.bottomInset,
    required this.onToggle,
    required this.onOpen,
    required this.onRetry,
    this.onCapture,
  });

  final ScrollController scroll;
  final List<Report> reports;
  final List<Report> visible;
  final Set<ReportLabel> hidden;
  final bool loading;
  final String? error;
  final int? selectedId;
  final double bottomInset;
  final ValueChanged<ReportLabel> onToggle;
  final ValueChanged<Report> onOpen;
  final VoidCallback onRetry;
  final VoidCallback? onCapture;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    final firstLoad = loading && reports.isEmpty && error == null;

    final String subtitle;
    if (firstLoad) {
      subtitle = 'Đang tải…';
    } else if (error != null && reports.isEmpty) {
      subtitle = 'Chưa tải được dữ liệu';
    } else if (error != null) {
      subtitle = 'Không cập nhật được, đang hiện dữ liệu cũ';
    } else {
      subtitle = '${reports.length} báo cáo';
    }

    final Widget body;
    if (firstLoad) {
      body = SliverList.list(children: [for (var i = 0; i < 4; i++) const _SkeletonRow()]);
    } else if (error != null && reports.isEmpty) {
      body = SliverToBoxAdapter(
        child: StateView(
          icon: Icons.cloud_off_rounded,
          iconColor: c.danger,
          title: 'Không kết nối được máy chủ',
          message: 'Kiểm tra kết nối mạng hoặc máy chủ RoadPulse, rồi thử lại.',
          actionLabel: 'Thử lại',
          onAction: onRetry,
        ),
      );
    } else if (reports.isEmpty) {
      body = SliverToBoxAdapter(
        child: StateView(
          icon: Icons.map_rounded,
          title: 'Chưa có báo cáo nào',
          message: 'Khi bạn ghi nhận một chỗ hư hỏng, nó sẽ hiện ở đây và trên bản đồ.',
          actionLabel: onCapture == null ? null : 'Ghi nhận ngay',
          onAction: onCapture,
        ),
      );
    } else if (visible.isEmpty) {
      body = const SliverToBoxAdapter(
        child: StateView(
          icon: Icons.filter_alt_off_rounded,
          title: 'Không có báo cáo phù hợp',
          message: 'Bật lại một loại ở trên để xem báo cáo.',
        ),
      );
    } else {
      final sorted = [...visible]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      body = SliverList.separated(
        itemCount: sorted.length,
        itemBuilder: (_, i) => _ReportRow(
          report: sorted[i],
          selected: sorted[i].id == selectedId,
          onTap: () => onOpen(sorted[i]),
        ),
        separatorBuilder: (_, _) =>
            Divider(height: 0.5, thickness: 0.5, indent: 72, color: c.separator),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
        boxShadow: [BoxShadow(color: c.shadow, blurRadius: 30, offset: const Offset(0, -6))],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
        child: CustomScrollView(
          controller: scroll,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.only(top: Space.xs),
                      width: 36,
                      height: 5,
                      decoration: BoxDecoration(
                        color: c.labelTertiary.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(Radii.capsule),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Báo cáo gần đây', style: RPText.title2.copyWith(color: c.label)),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: RPText.subhead.copyWith(
                            color: error != null ? c.danger : c.labelSecondary,
                            fontFeatures: RPText.tabular,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                      itemCount: ReportLabel.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: Space.xs),
                      itemBuilder: (_, i) {
                        final label = ReportLabel.values[i];
                        return _FilterPill(
                          label: label,
                          count: reports.where((r) => r.label == label).length,
                          active: !hidden.contains(label),
                          onTap: () => onToggle(label),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                ],
              ),
            ),
            body,
            SliverToBoxAdapter(child: SizedBox(height: bottomInset + Space.xs)),
          ],
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final ReportLabel label;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    final tint = label.color(c);
    final duration = Motion.of(context, Motion.quick);
    return Semantics(
      toggled: active,
      label: '${label.title}, $count báo cáo',
      excludeSemantics: true,
      child: Pressable(
        onPressed: onTap,
        pressedScale: 0.94,
        child: AnimatedContainer(
          duration: duration,
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          decoration: BoxDecoration(
            color: active ? tint.withValues(alpha: 0.12) : c.fill,
            borderRadius: BorderRadius.circular(Radii.capsule),
            border: Border.all(color: active ? tint.withValues(alpha: 0.4) : Colors.transparent),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: duration,
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? tint : c.labelTertiary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label.title,
                style: RPText.subhead.copyWith(
                  color: active ? c.label : c.labelSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: RPText.footnote.copyWith(
                  color: c.labelSecondary,
                  fontFeatures: RPText.tabular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow({required this.report, required this.selected, required this.onTap});

  final Report report;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    final r = report;
    final tint = r.label.color(c);
    final meta = r.byDetector && r.confidence != null
        ? 'AI · ${(r.confidence! * 100).round()}%'
        : 'Người dùng';

    return Pressable(
      onPressed: onTap,
      pressedScale: 0.98,
      semanticLabel: '${r.label.title}, ${timeAgo(r.createdAt)}, $meta',
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.quick),
        color: selected ? c.fill : Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(r.label.icon, size: 20, color: tint),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.label.title, style: RPText.headline.copyWith(color: c.label)),
                  const SizedBox(height: 2),
                  Text(
                    '${timeAgo(r.createdAt)} · $meta',
                    style: RPText.footnote.copyWith(
                      color: c.labelSecondary,
                      fontFeatures: RPText.tabular,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.labelTertiary),
          ],
        ),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.sm),
      child: Row(
        children: [
          Skeleton(width: 40, height: 40, radius: 20),
          SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Skeleton(width: 110, height: 14),
                SizedBox(height: Space.xs),
                Skeleton(width: 170, height: 11),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
