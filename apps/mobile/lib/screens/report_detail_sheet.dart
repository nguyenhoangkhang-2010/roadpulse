import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../api.dart';
import '../design/colors.dart';
import '../design/components.dart';
import '../design/pressable.dart';
import '../design/report_style.dart';
import '../design/tokens.dart';

Future<void> showReportDetail(BuildContext context, Report report) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    sheetAnimationStyle: AnimationStyle(
      duration: Motion.of(context, Motion.emphasized),
      reverseDuration: Motion.of(context, Motion.standard),
      curve: Motion.curve,
    ),
    builder: (_) => ReportDetailSheet(report: report),
  );
}

/// Solid sheet: this is reading content, so no glass here.
class ReportDetailSheet extends StatelessWidget {
  const ReportDetailSheet({super.key, required this.report});

  final Report report;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    final r = report;
    final tint = r.label.color(c);

    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
      ),
      padding: EdgeInsets.fromLTRB(
        Space.lg,
        Space.xs,
        Space.lg,
        Space.lg + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: _Grabber()),
          const SizedBox(height: Space.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(r.label.icon, size: 28, color: tint),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(r.label.title, style: RPText.title2.copyWith(color: c.label)),
                    const SizedBox(height: 2),
                    Text(
                      '${timeAgo(r.createdAt)} · ${clockAndDate(r.createdAt)}',
                      style: RPText.subhead.copyWith(
                        color: c.labelSecondary,
                        fontFeatures: RPText.tabular,
                      ),
                    ),
                  ],
                ),
              ),
              Pressable(
                onPressed: () => Navigator.of(context).maybePop(),
                semanticLabel: 'Đóng',
                pressedScale: 0.88,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
                  child: Icon(Icons.close_rounded, size: 18, color: c.labelSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xl),
          _Group(
            children: [
              _InfoRow(
                icon: Icons.place_rounded,
                title: 'Vị trí',
                value: '${r.lat.toStringAsFixed(5)}, ${r.lng.toStringAsFixed(5)}',
                trailing: Pressable(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: '${r.lat}, ${r.lng}'));
                    showToast(
                      context,
                      message: 'Đã sao chép toạ độ',
                      icon: Icons.content_copy_rounded,
                      iconColor: c.info,
                    );
                  },
                  semanticLabel: 'Sao chép toạ độ',
                  child: Padding(
                    padding: const EdgeInsets.all(Space.xs),
                    child: Icon(Icons.content_copy_rounded, size: 19, color: c.accent),
                  ),
                ),
              ),
              _InfoRow(
                icon: r.byDetector ? Icons.auto_awesome_rounded : Icons.person_rounded,
                title: 'Nguồn',
                value: r.sourceText,
              ),
              if (r.confidence != null) _ConfidenceRow(value: r.confidence!, color: tint),
              if (r.note != null && r.note!.isNotEmpty)
                _InfoRow(icon: Icons.notes_rounded, title: 'Ghi chú', value: r.note!),
            ],
          ),
        ],
      ),
    );
  }
}

class _Grabber extends StatelessWidget {
  const _Grabber();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 5,
      decoration: BoxDecoration(
        color: context.rp.labelTertiary.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(Radii.capsule),
      ),
    );
  }
}

/// Inset grouped list, as in iOS settings-style detail screens.
class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    return Container(
      decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(Radii.md)),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 0.5, thickness: 0.5, indent: 50, color: c.separator),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.title, required this.value, this.trailing});

  final IconData icon;
  final String title;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.xs, Space.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: c.labelSecondary),
          const SizedBox(width: Space.md - 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: RPText.footnote.copyWith(color: c.labelSecondary)),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: RPText.body.copyWith(color: c.label, fontFeatures: RPText.tabular),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing! else const SizedBox(width: Space.xs),
        ],
      ),
    );
  }
}

class _ConfidenceRow extends StatelessWidget {
  const _ConfidenceRow({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.rp;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.speed_rounded, size: 20, color: c.labelSecondary),
          const SizedBox(width: Space.md - 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Độ tin cậy của AI',
                      style: RPText.footnote.copyWith(color: c.labelSecondary),
                    ),
                    const Spacer(),
                    Text(
                      '${(value * 100).round()}%',
                      style: RPText.headline.copyWith(color: c.label, fontFeatures: RPText.tabular),
                    ),
                  ],
                ),
                const SizedBox(height: Space.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.capsule),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: value),
                    duration: Motion.of(context, Motion.emphasized),
                    curve: Motion.curve,
                    builder: (_, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 6,
                      color: color,
                      backgroundColor: c.separator,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
