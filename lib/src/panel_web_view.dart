import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:multiscreen_preview/src/panel_viewport.dart';

/// Projects pixels from the active opt-in WebView. The native
/// child keeps its phone constraints, focus, history and scroll position.
class PanelWebView extends SingleChildRenderObjectWidget {
  const PanelWebView({
    required this.capture,
    this.publicPage,
    this.createGalleryAccess,
    required super.child,
    super.key,
  });

  final Future<Uint8List?> Function() capture;
  final Uri? publicPage;
  final Future<Uri?> Function()? createGalleryAccess;
  @override
  PanelWebViewBox createRenderObject(BuildContext context) {
    final box = PanelWebViewBox();
    updateRenderObject(context, box);
    return box;
  }

  @override
  void updateRenderObject(BuildContext context, PanelWebViewBox renderObject) {
    renderObject
      ..capture = capture
      ..publicPage = publicPage
      ..createGalleryAccess = createGalleryAccess
      ..current = ModalRoute.isCurrentOf(context) != false
      ..projected = PanelViewport.maybeOf(context)?.size != null;
  }
}

class PanelWebViewBox extends RenderProxyBox {
  static final _attached = <PanelWebViewBox>{};
  late Future<Uint8List?> Function() capture;
  Uri? publicPage;
  Future<Uri?> Function()? createGalleryAccess;
  bool current = false;
  ui.Image? snapshot;
  bool _projected = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _attached.add(this);
  }

  @override
  void detach() {
    _attached.remove(this);
    super.detach();
  }

  set projected(bool value) {
    if (value == _projected) return;
    _projected = value;
    markNeedsLayout();
    markNeedsPaint();
  }

  @override
  void performLayout() {
    if (_projected && constraints.isTight) {
      size = constraints.biggest;
    } else {
      super.performLayout();
    }
  }

  @override
  bool paintsChild(RenderObject child) => !_projected;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_projected) {
      super.paint(context, offset);
    } else if (snapshot case final image? when current) {
      paintImage(
        canvas: context.canvas,
        rect: offset & size,
        image: image,
        fit: BoxFit.contain,
      );
    }
  }
}

/// Holds at most one decoded viewport, shared by all profiles. Polling also
/// picks up provider-side scrolling and edits that do not rebuild Flutter.
class PanelWebViewFrames {
  PanelWebViewBox? _source;
  Uint8List? _bytes;
  Duration? _lastRead;
  ui.Image? _image;

  Uri? get publicPage => _source?.publicPage;
  PanelWebViewBox? get gallery {
    final source = _source;
    return source != null &&
            source.attached &&
            source.current &&
            source.createGalleryAccess != null
        ? source
        : null;
  }

  PanelWebViewBox? get mirroredSurface => _image == null ? null : _source;

  void clear() {
    _source?.snapshot = null;
    _image?.dispose();
    _image = null;
    _source = null;
    _bytes = null;
    _lastRead = null;
  }

  Future<bool> refresh(Duration now) async {
    final source = PanelWebViewBox._attached
        .where((box) => box.current)
        .singleOrNull;
    final changed = source != _source;
    if (changed) clear();
    if (source == null) return changed;
    if (_lastRead case final previous?) {
      if (now - previous < const Duration(milliseconds: 650)) return false;
    }
    _source = source;
    _lastRead = now;
    Uint8List? bytes;
    try {
      bytes = await source.capture();
    } on PlatformException {
      // A detached WebView has no pixels to project.
    } on MissingPluginException {
      // A panel APK built before native snapshots uses the device fallback.
    }
    if (!source.attached || !source.current || source != _source) return true;
    if (!changed && listEquals(_bytes, bytes)) return false;
    ui.Image? image;
    if (bytes != null) {
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        image = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
    }
    if (!source.attached || !source.current || source != _source) {
      image?.dispose();
      return true;
    }
    source.snapshot = image;
    _image?.dispose();
    _bytes = bytes;
    _image = image;
    return true;
  }
}
