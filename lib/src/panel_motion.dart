import 'package:flutter/widgets.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart' show Drawer;
import 'package:multiscreen_preview/src/panel_artwork.dart';

/// Samples effects that only exist during a synchronous viewport projection.
/// The next capture reuses the start times of effects still on this screen.
class PanelMotion {
  PanelMotion(
    this.now,
    this._previous, {
    this.browserPlayback = false,
    this.drawerOnly = false,
    this.assets = const {},
  });

  final Duration now;
  final bool browserPlayback;
  final bool drawerOnly;
  final Map<String, String> assets;
  final Map<Object, Duration> _previous;
  final starts = <Object, Duration>{};
  bool animating = false;

  double progress(Object effect, Duration duration, {bool repeat = false}) {
    final start = _start(effect);
    final t = (now - start).inMicroseconds / duration.inMicroseconds;
    if (repeat || t < 1) animating = true;
    return repeat ? t % 1 : t.clamp(0.0, 1.0);
  }

  Duration _start(Object effect) => starts[effect] = _previous[effect] ?? now;

  bool playsInBrowser(BuildContext context) =>
      browserPlayback &&
      (!drawerOnly || context.findAncestorWidgetOfExactType<Drawer>() != null);

  Animation<double> growth(
    BuildContext context,
    Object effect,
    Duration duration,
  ) {
    if (playsInBrowser(context)) return PanelGrowth(_start(effect), duration);
    return AlwaysStoppedAnimation(
      Curves.easeInOut.transform(progress(effect, duration)),
    );
  }

  Widget Function(BuildContext, Widget, LottieComposition?) artwork({
    required bool repeat,
    Duration? period,
  }) => (context, child, composition) {
    if (composition == null ||
        child is! Lottie ||
        !TickerMode.valuesOf(context).enabled) {
      return child;
    }
    final key = (identityHashCode(ModalRoute.of(context)), composition);
    final duration = period ?? composition.duration;
    if (playsInBrowser(context)) {
      final source = context
          .findAncestorWidgetOfExactType<LottieBuilder>()
          ?.lottie;
      final asset = source is AssetLottie ? assets[source.assetName] : null;
      if (asset != null) {
        final start = _start(key);
        final scale = context.findAncestorWidgetOfExactType<ScaleTransition>();
        final growth = scale?.scale;
        return PanelArtwork({
          'asset': asset,
          'repeat': repeat,
          'fill': child.fit == BoxFit.fill,
          'start': start.inMicroseconds,
          'duration': duration.inMilliseconds,
          'paints': _paints(child.delegates),
          if (growth is PanelGrowth)
            'growth': [
              (scale!.alignment.x + 1) / 2,
              (scale.alignment.y + 1) / 2,
              growth.start.inMicroseconds,
              growth.duration.inMilliseconds,
            ],
        }, child: child);
      }
    }
    final value = progress(key, duration, repeat: repeat);
    // Retain the Lottie element if the physical layout also uses this artwork.
    return Lottie(
      composition: composition,
      controller: AlwaysStoppedAnimation(value),
      delegates: child.delegates,
      frameRate: child.frameRate,
      width: child.width,
      height: child.height,
      fit: child.fit,
      alignment: child.alignment,
    );
  };
}

Map<String, Object?> _paints(LottieDelegates? delegates) {
  final paints = <String, Object?>{};
  for (final delegate
      in delegates?.values ?? const <ValueDelegate<dynamic>>[]) {
    final name = delegate.keyPath.last;
    final value = delegate.value;
    if (value is Color) paints['color/$name'] = value.toARGB32();
    if (value is List<Color>) {
      paints['gradient/$name'] = value
          .map((color) => color.toARGB32())
          .toList();
    }
    if (value is Offset) {
      paints['scale/$name'] = [value.dx * 100, value.dy * 100];
    }
    if (value is int) paints['opacity/$name'] = value;
    if (value is double) paints['rotation/$name'] = value;
  }
  return paints;
}

class PanelGrowth extends AlwaysStoppedAnimation<double> {
  const PanelGrowth(this.start, this.duration) : super(1);
  final Duration start;
  final Duration duration;
}
