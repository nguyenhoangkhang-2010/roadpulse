import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../api.dart';
import '../design/colors.dart';
import '../design/components.dart';
import '../design/glass.dart';
import '../design/pressable.dart';
import '../design/report_style.dart';
import '../design/tokens.dart';

/// Capture: full-bleed camera, GPS status, category picker and send button.
///
/// Phase 1: the user picks the category and sends the current location.
/// Phase 1b: an on-device YOLO detector will fill the category and confidence
/// automatically from the camera stream (see ml/README.md).
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.api, this.active = true, this.onSent});

  final ApiClient api;

  /// False while another tab is showing; the camera preview pauses to save power.
  final bool active;
  final VoidCallback? onSent;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

enum _SendState { idle, sending, sent }

class _ReportScreenState extends State<ReportScreen> {
  CameraController? _camera;
  String? _cameraError;

  StreamSubscription<Position>? _gpsSub;
  Position? _position;
  String? _gpsError;

  ReportLabel _label = ReportLabel.pothole;
  _SendState _send = _SendState.idle;

  @override
  void initState() {
    super.initState();
    _initCamera();
    _initGps();
  }

  @override
  void didUpdateWidget(ReportScreen old) {
    super.didUpdateWidget(old);
    final cam = _camera;
    if (cam == null || !cam.value.isInitialized || old.active == widget.active) return;
    (widget.active ? cam.resumePreview() : cam.pausePreview()).catchError((_) {});
  }

  @override
  void dispose() {
    _gpsSub?.cancel();
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'Thiết bị không có camera');
        return;
      }
      final back = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(back, ResolutionPreset.high, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (_) {
      if (mounted) setState(() => _cameraError = 'Chưa được cấp quyền camera');
    }
  }

  Future<void> _ensureLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Hãy bật định vị');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw Exception('Chưa có quyền vị trí');
    }
  }

  Future<void> _initGps() async {
    try {
      await _ensureLocationPermission();
      _gpsSub =
          Geolocator.getPositionStream(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.high,
              distanceFilter: 3,
            ),
          ).listen(
            (p) {
              if (!mounted) return;
              setState(() {
                _position = p;
                _gpsError = null;
              });
            },
            onError: (_) {
              if (mounted) setState(() => _gpsError = 'Mất tín hiệu GPS');
            },
          );
    } catch (e) {
      if (mounted) setState(() => _gpsError = _message(e));
    }
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');

  Future<void> _submit() async {
    if (_send != _SendState.idle) return;
    setState(() => _send = _SendState.sending);
    try {
      var pos = _position;
      if (pos == null) {
        await _ensureLocationPermission();
        pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
        );
      }
      await widget.api.createReport(lat: pos.latitude, lng: pos.longitude, label: _label);
      HapticFeedback.mediumImpact();
      if (!mounted) return;
      setState(() => _send = _SendState.sent);
      showToast(context, message: 'Đã gửi báo cáo ${_label.title.toLowerCase()}');
      widget.onSent?.call();
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    } catch (e) {
      HapticFeedback.heavyImpact();
      if (mounted) {
        showToast(
          context,
          message: _message(e),
          icon: Icons.error_rounded,
          iconColor: context.rp.danger,
        );
      }
    } finally {
      if (mounted) setState(() => _send = _SendState.idle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cameraReady = _camera?.value.isInitialized ?? false;
    final bottomInset = MediaQuery.paddingOf(context).bottom + kTabBarClearance;

    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _CameraLayer(controller: _camera),
          // Darken top and bottom so the glass controls read on any scene.
          const IgnorePointer(child: _Scrim()),
          if (cameraReady)
            const _Viewfinder()
          else if (_cameraError != null)
            Align(
              alignment: const Alignment(0, -0.3),
              child: _CameraUnavailable(reason: _cameraError!),
            ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, 0),
                child: Row(
                  children: [
                    const _Wordmark(),
                    const Spacer(),
                    _GpsStatus(position: _position, error: _gpsError),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: Space.md,
            right: Space.md,
            bottom: bottomInset + Space.md,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _CategoryPicker(
                  selected: _label,
                  onChanged: (l) {
                    selectionHaptic();
                    setState(() => _label = l);
                  },
                ),
                const SizedBox(height: Space.xl),
                // The saturated light-mode hues keep the white glyph legible.
                _SendButton(state: _send, color: _label.color(RPColors.light), onPressed: _submit),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraLayer extends StatelessWidget {
  const _CameraLayer({required this.controller});

  final CameraController? controller;

  @override
  Widget build(BuildContext context) {
    final cam = controller;
    if (cam == null || !cam.value.isInitialized || cam.value.previewSize == null) {
      return const SizedBox.shrink();
    }
    final size = cam.value.previewSize!;
    // previewSize is landscape; swap it so the preview covers a portrait screen.
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(width: size.height, height: size.width, child: CameraPreview(cam)),
      ),
    );
  }
}

class _Scrim extends StatelessWidget {
  const _Scrim();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.18, 0.55, 1],
          colors: [Color(0x80000000), Color(0x00000000), Color(0x00000000), Color(0xA6000000)],
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    return Glass(
      tone: GlassTone.dark,
      padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.md, Space.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: RPColors.dark.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: Space.xs),
          Text('RoadPulse', style: RPText.headline.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

class _GpsStatus extends StatelessWidget {
  const _GpsStatus({required this.position, required this.error});

  final Position? position;
  final String? error;

  @override
  Widget build(BuildContext context) {
    const c = RPColors.dark;
    final (Color dot, String text) = switch ((position, error)) {
      (_, final String e) => (c.danger, e),
      (final Position p, _) => (c.success, 'GPS ±${p.accuracy.round()} m'),
      _ => (c.warning, 'Đang định vị…'),
    };
    return Semantics(
      label: 'Trạng thái vị trí: $text',
      excludeSemantics: true,
      child: Glass(
        tone: GlassTone.dark,
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs + 1),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: Motion.of(context, Motion.standard),
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
            ),
            const SizedBox(width: Space.xs),
            Text(
              text,
              style: RPText.footnote.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontFeatures: RPText.tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Corner brackets marking where the road should sit in frame.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Align(
        alignment: const Alignment(0, -0.32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 250, height: 180, child: CustomPaint(painter: _CornerPainter())),
            const SizedBox(height: Space.md),
            Text(
              'Hướng camera về mặt đường phía trước',
              style: RPText.subhead.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                shadows: const [Shadow(color: Color(0x99000000), blurRadius: 8)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const len = 30.0;
    const r = 18.0;
    final paint = Paint()
      ..color = const Color(0xF2FFFFFF)
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;

    Path corner(double x, double y, double dx, double dy) => Path()
      ..moveTo(x, y + dy * len)
      ..lineTo(x, y + dy * r)
      ..quadraticBezierTo(x, y, x + dx * r, y)
      ..lineTo(x + dx * len, y);

    canvas
      ..drawPath(corner(0, 0, 1, 1), paint)
      ..drawPath(corner(w, 0, -1, 1), paint)
      ..drawPath(corner(0, h, 1, -1), paint)
      ..drawPath(corner(w, h, -1, -1), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CameraUnavailable extends StatelessWidget {
  const _CameraUnavailable({required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    const c = RPColors.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.no_photography_rounded, size: 34, color: Color(0x99FFFFFF)),
          const SizedBox(height: Space.sm),
          Text(
            reason,
            textAlign: TextAlign.center,
            style: RPText.headline.copyWith(color: c.label),
          ),
          const SizedBox(height: Space.xxs),
          Text(
            'Bạn vẫn gửi được báo cáo bằng vị trí hiện tại.',
            textAlign: TextAlign.center,
            style: RPText.subhead.copyWith(color: c.labelSecondary),
          ),
        ],
      ),
    );
  }
}

/// Glass segmented control. A white lens slides to the chosen category.
class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.selected, required this.onChanged});

  final ReportLabel selected;
  final ValueChanged<ReportLabel> onChanged;

  @override
  Widget build(BuildContext context) {
    const c = RPColors.dark;
    const labels = ReportLabel.values;
    final index = labels.indexOf(selected);
    final duration = Motion.of(context, Motion.standard);

    return Glass(
      tone: GlassTone.dark,
      radius: 24,
      padding: const EdgeInsets.all(5),
      child: SizedBox(
        height: 62,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth / labels.length;
            return Stack(
              children: [
                AnimatedPositioned(
                  duration: duration,
                  curve: Motion.curve,
                  left: w * index,
                  top: 0,
                  bottom: 0,
                  width: w,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xF5FFFFFF),
                      borderRadius: BorderRadius.circular(19),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final label in labels)
                      Expanded(
                        child: Semantics(
                          selected: label == selected,
                          button: true,
                          label: label.title,
                          excludeSemantics: true,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => label == selected ? null : onChanged(label),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  label.icon,
                                  size: 22,
                                  color: label == selected
                                      ? label.color(RPColors.light)
                                      : Colors.white70,
                                ),
                                const SizedBox(height: 3),
                                AnimatedDefaultTextStyle(
                                  duration: duration,
                                  style: RPText.caption.copyWith(
                                    color: label == selected ? const Color(0xFF111214) : c.label,
                                    fontWeight: label == selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                  child: Text(
                                    label.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Shutter-style send control. The core takes the category's color and
/// morphs: arrow → spinner → checkmark.
class _SendButton extends StatelessWidget {
  const _SendButton({required this.state, required this.color, required this.onPressed});

  final _SendState state;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final duration = Motion.of(context, Motion.standard);
    final core = state == _SendState.sent ? RPColors.light.success : color;
    final Widget glyph = switch (state) {
      _SendState.idle => const Icon(
        Icons.arrow_upward_rounded,
        key: ValueKey('idle'),
        size: 32,
        color: Colors.white,
      ),
      _SendState.sending => const SizedBox.square(
        key: ValueKey('sending'),
        dimension: 26,
        child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
      ),
      _SendState.sent => const Icon(
        Icons.check_rounded,
        key: ValueKey('sent'),
        size: 34,
        color: Colors.white,
      ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Pressable(
          onPressed: onPressed,
          pressedScale: 0.9,
          semanticLabel: 'Gửi báo cáo',
          child: Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: AnimatedContainer(
              duration: duration,
              curve: Motion.curve,
              decoration: BoxDecoration(color: core, shape: BoxShape.circle),
              child: Center(
                child: AnimatedSwitcher(
                  duration: duration,
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween(begin: 0.6, end: 1.0).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: glyph,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Space.xs),
        Text(
          switch (state) {
            _SendState.idle => 'Gửi tại vị trí này',
            _SendState.sending => 'Đang gửi…',
            _SendState.sent => 'Đã gửi',
          },
          style: RPText.footnote.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            shadows: const [Shadow(color: Color(0x99000000), blurRadius: 8)],
          ),
        ),
      ],
    );
  }
}
