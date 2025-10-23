import 'dart:math' as math;
import 'package:flutter/material.dart' hide Card;
import 'card.dart';

class CardFlipController extends ChangeNotifier {
  bool _isFront = true;
  bool get isFront => _isFront;

  void showFront() {
    if (!_isFront) {
      _isFront = true;
      notifyListeners();
    }
  }

  void showBack() {
    if (_isFront) {
      _isFront = false;
      notifyListeners();
    }
  }

  void flip() {
    _isFront = !_isFront;
    notifyListeners();
  }

}

class PlayingCardView extends StatefulWidget {

  final Widget front;
  final Widget back;
  final Duration duration;
  final Curve curve;
  final CardFlipController? controller;

  /// Dimensions : soit width/height, soit aspectRatio (par défaut ~2.5:3.5)
  final double? width;
  final double? height;
  final double aspectRatio;

  /// Si true, un simple tap déclenche le flip.
  /// Si [fullSpin] est true, l'animation fait 360° (revient sur la même face).
  final bool fullSpin; // si true, fait un tour complet (360°)
  final bool flipOnTap;

  const PlayingCardView({
    super.key,
    required this.front,
    required this.back,
    this.controller,
    this.duration = const Duration(milliseconds: 350),
    this.curve = Curves.easeInOut,
    this.width,
    this.height,
    this.aspectRatio = 2.5 / 3.5,
    this.flipOnTap = true,
    this.fullSpin = false,
  });

  @override
  State<PlayingCardView> createState() => _PlayingCardViewState();
}

class _PlayingCardViewState extends State<PlayingCardView> with SingleTickerProviderStateMixin {

  late final AnimationController _ctrl;
  late Animation<double> _anim;
  late CardFlipController _external;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(vsync: this, duration: widget.duration, value: 0.0);
    _anim = CurvedAnimation(parent: _ctrl, curve: widget.curve);
    _external = widget.controller ?? CardFlipController();
    _external.addListener(_onExternalChanged);
  }

  @override
  void didUpdateWidget(covariant PlayingCardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onExternalChanged);
      _external = widget.controller ?? CardFlipController();
      _external.addListener(_onExternalChanged);
      _syncWithExternal();
    }
  }

  void _onExternalChanged() {
    if (_external.isFront) {
      _ctrl.animateBack(0.0);
    } else {
      _ctrl.animateTo(1.0);
    }
  }

  void _syncWithExternal() {
    if (_external.isFront) {
      _ctrl.value = 0.0;
    } else {
      _ctrl.value = 1.0;
    }
  }

  @override
  void dispose() {
    _external.removeListener(_onExternalChanged);
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.flipOnTap) {
      _external.flip();
    }
  }

  @override
  Widget build(BuildContext context) {
    final box = _sizedBox(
      child: GestureDetector(
        onTap: _onTap,
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, _) {
            final total = widget.fullSpin ? 2 * math.pi : math.pi;
            final angle = _anim.value * total;
            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateY(angle);
            final bool showFront = widget.fullSpin
                ? (angle <= math.pi / 2 || angle >= 3 * math.pi / 2)
                : (angle <= math.pi / 2);
            return Transform(
              alignment: Alignment.center,
              transform: transform,
              child: Stack(
                children: [
                  _face(
                    visible: showFront,
                    child: widget.front
                  ),
                  Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _face(
                      visible: !showFront,
                      child: widget.back
                    )
                  )
                ]
              )
            );
          }
        )
      )
    );

    return box;
  }

  Widget _sizedBox({required Widget child}) {
    if (widget.width != null && widget.height != null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: FittedBox(
          fit: BoxFit.contain,
          child: AspectRatio(aspectRatio: widget.aspectRatio, child: child),
        )
      );
    }
    return AspectRatio(aspectRatio: widget.aspectRatio, child: child);
  }

  Widget _face({required bool visible, required Widget child}) {
    return IgnorePointer(
      ignoring: !visible,
      child: Opacity(
        opacity: visible ? 1.0: 0.0,
        child: child,
      )
    );
  }

}