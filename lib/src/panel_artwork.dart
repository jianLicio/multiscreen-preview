import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The two paints preserve the actual clips and foreground of the Flutter
/// scene. The browser plays the bundled artwork between those two surfaces.
class PanelArtwork extends SingleChildRenderObjectWidget {
  const PanelArtwork(this.spec, {required super.child, super.key});

  final Map<String, Object?> spec;

  @override
  PanelArtworkBox createRenderObject(BuildContext context) =>
      PanelArtworkBox(spec);

  @override
  void updateRenderObject(BuildContext context, PanelArtworkBox renderObject) {
    renderObject.spec = spec;
    renderObject.cutout = false;
  }
}

class PanelArtworkBox extends RenderProxyBox {
  PanelArtworkBox(this.spec);
  Map<String, Object?> spec;
  bool _cutout = false;

  set cutout(bool value) {
    if (value == _cutout) return;
    _cutout = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_cutout) {
      context.canvas.drawRect(
        offset & size,
        Paint()..blendMode = BlendMode.clear,
      );
    }
  }

  Map<String, Object?>? placement(RenderBox root) {
    if (!hasSize || size.isEmpty) return null;
    final transform = getTransformTo(root);
    final m = transform.storage;
    var clip = Offset.zero & root.size;
    RenderObject node = this;
    while (node != root) {
      final ancestor = node.parent!;
      if (!ancestor.paintsChild(node)) return null;
      final bounds = ancestor.describeApproximatePaintClip(node);
      if (bounds != null) {
        clip = clip.intersect(
          MatrixUtils.transformRect(ancestor.getTransformTo(root), bounds),
        );
      }
      node = ancestor;
    }
    if (!clip.overlaps(
      MatrixUtils.transformRect(transform, Offset.zero & size),
    )) {
      return null;
    }
    return {
      ...spec,
      'size': [size.width, size.height],
      'matrix': [m[0], m[1], m[4], m[5], m[12], m[13]],
      'clip': [clip.left, clip.top, clip.width, clip.height],
    };
  }
}
