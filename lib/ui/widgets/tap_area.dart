import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets a finger hit a small control: touches up to [min] across, centred on
/// [child], count as touches on it. Takes no room, so the page looks the same.
/// Everything inside is read out as one control.
class TapArea extends SingleChildRenderObjectWidget {
  final double min;
  const TapArea({super.key, this.min = 48, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderTapArea(min);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) =>
      (renderObject as _RenderTapArea).min = min;
}

class _RenderTapArea extends RenderProxyBox {
  _RenderTapArea(this._min);

  double _min;
  set min(double value) {
    if (value == _min) return;
    _min = value;
    markNeedsSemanticsUpdate();
  }

  Rect get _area => Rect.fromCenter(
        center: size.center(Offset.zero),
        width: size.width < _min ? _min : size.width,
        height: size.height < _min ? _min : size.height,
      );

  @override
  Rect get semanticBounds => _area;

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position)) return super.hitTest(result, position: position);
    if (!_area.contains(position)) return false;
    final middle = size.center(Offset.zero);
    final inside = Offset(
      position.dx >= 0 && position.dx < size.width ? position.dx : middle.dx,
      position.dy >= 0 && position.dy < size.height ? position.dy : middle.dy,
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(inside),
      position: inside,
      hitTest: (result, _) => child!.hitTest(result, position: inside),
    );
  }
}
