import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:multiscreen_preview/src/panel_viewport.dart';

/// Draws the Android-owned strip in the projected image's logical coordinates.
/// The nearest painted annotation wins, just as it does on Flutter's RenderView.
void paintPanelStatusBar(Canvas canvas, RenderRepaintBoundary box, bool dark) {
  const height = PanelSurface.statusBarHeight;
  final width = box.size.width;
  final layer = box.debugLayer! as OffsetLayer;
  final style = layer.find<SystemUiOverlayStyle>(
    layer.offset + Offset(width / 2, height / 2),
  );
  final background = style?.statusBarColor;
  if (background != null) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width, height),
      Paint()..color = background,
    );
  }
  final brightness =
      style?.statusBarIconBrightness ??
      (dark ? Brightness.light : Brightness.dark);
  final ink = brightness == Brightness.light
      ? const Color(0xffffffff)
      : const Color(0xff161616);
  final paint = Paint()..color = ink;
  final clock =
      ui.ParagraphBuilder(ui.ParagraphStyle(fontSize: 14, fontFamily: 'Roboto'))
        ..pushStyle(ui.TextStyle(color: ink, fontWeight: FontWeight.w500))
        ..addText('12:00');
  final paragraph = clock.build()
    ..layout(const ui.ParagraphConstraints(width: 56));
  canvas.drawParagraph(paragraph, Offset(9, (height - paragraph.height) / 2));
  paragraph.dispose();
  // Filled Wi-Fi fan, full cellular signal and a full battery.
  canvas.drawPath(
    Path()
      ..moveTo(width - 59, 8)
      ..quadraticBezierTo(width - 51, 2, width - 43, 8)
      ..lineTo(width - 51, 18)
      ..close(),
    paint,
  );
  canvas.drawPath(
    Path()
      ..moveTo(width - 41, 18)
      ..lineTo(width - 29, 6)
      ..lineTo(width - 29, 18)
      ..close(),
    paint,
  );
  canvas.drawRRect(
    RRect.fromLTRBR(width - 22, 6, width - 13, 19, const Radius.circular(1.5)),
    paint,
  );
  canvas.drawRect(Rect.fromLTWH(width - 20, 4, 5, 3), paint);
}
