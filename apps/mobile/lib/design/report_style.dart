import 'package:flutter/material.dart';

import '../api.dart';
import 'colors.dart';

/// Presentation of report categories. Kept out of api.dart so the data layer
/// holds only what the server sends.
extension ReportLabelStyle on ReportLabel {
  String get title => switch (this) {
        ReportLabel.pothole => 'Ổ gà',
        ReportLabel.crack => 'Vết nứt',
        ReportLabel.flood => 'Ngập nước',
        ReportLabel.other => 'Khác',
      };

  IconData get icon => switch (this) {
        ReportLabel.pothole => Icons.trip_origin_rounded,
        ReportLabel.crack => Icons.bolt_rounded,
        ReportLabel.flood => Icons.water_drop_rounded,
        ReportLabel.other => Icons.flag_rounded,
      };

  Color color(RPColors c) => switch (this) {
        ReportLabel.pothole => c.pothole,
        ReportLabel.crack => c.crack,
        ReportLabel.flood => c.flood,
        ReportLabel.other => c.other,
      };
}

extension ReportStyle on Report {
  bool get byDetector => source == 'detector';

  String get sourceText => byDetector ? 'AI trên điện thoại' : 'Người dùng báo cáo';
}

/// "Vừa xong", "5 phút trước", "3 giờ trước", "2 ngày trước".
String timeAgo(DateTime time) {
  final diff = DateTime.now().difference(time.toLocal());
  if (diff.inMinutes < 1) return 'Vừa xong';
  if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
  if (diff.inHours < 24) return '${diff.inHours} giờ trước';
  return '${diff.inDays} ngày trước';
}

/// "14:32 · 13/12/2026"
String clockAndDate(DateTime time) {
  final t = time.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(t.hour)}:${two(t.minute)} · ${two(t.day)}/${two(t.month)}/${t.year}';
}
