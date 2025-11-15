import 'dart:math' as math;
import 'package:flutter/material.dart' hide Card;
import '../models/card.dart';

/// Contrôleur pour gérer l'état face/dos de la carte
/// Inspiré de lib/cards/card_widget.dart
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

/// Widget pour afficher une carte avec ou sans animation de retournement
/// Inspiré de lib/cards/card_widget.dart
class PlayingCardView extends StatefulWidget {
  final Card card;
  final bool showFront;
  final double width;
  final bool enableFlip;
  final CardFlipController? controller;
  final Duration duration;
  final Curve curve;

  const PlayingCardView({
    super.key,
    required this.card,
    this.showFront = true,
    this.width = 80,
    this.enableFlip = false,
    this.controller,
    this.duration = const Duration(milliseconds: 350),
    this.curve = Curves.easeInOut,
  });

  @override
  State<PlayingCardView> createState() => _PlayingCardViewState();
}

class _PlayingCardViewState extends State<PlayingCardView>
    with SingleTickerProviderStateMixin {

  late final AnimationController _ctrl;
  late Animation<double> _anim;
  late CardFlipController _external;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
        vsync: this,
        duration: widget.duration,
        value: widget.showFront ? 0.0 : 1.0
    );
    _anim = CurvedAnimation(parent: _ctrl, curve: widget.curve);
    _external = widget.controller ?? CardFlipController();

    if (widget.enableFlip) {
      _external.addListener(_onExternalChanged);
    }
  }

  @override
  void didUpdateWidget(covariant PlayingCardView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onExternalChanged);
      _external = widget.controller ?? CardFlipController();
      if (widget.enableFlip) {
        _external.addListener(_onExternalChanged);
        _syncWithExternal();
      }
    }

    // Synchroniser l'état showFront si pas d'animation
    if (!widget.enableFlip && oldWidget.showFront != widget.showFront) {
      _ctrl.value = widget.showFront ? 0.0 : 1.0;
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
    if (widget.enableFlip) {
      _external.removeListener(_onExternalChanged);
    }
    _ctrl.dispose();
    super.dispose();
  }

  void _onTap() {
    if (widget.enableFlip) {
      _external.flip();
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = widget.width * 1.4;

    if (!widget.enableFlip) {
      // Version simple sans animation
      return _buildSimpleCard(height);
    }

    // Version avec animation de flip
    return GestureDetector(
      onTap: _onTap,
      child: SizedBox(
        width: widget.width,
        height: height,
        child: AnimatedBuilder(
          animation: _anim,
          builder: (context, _) {
            final angle = _anim.value * math.pi;
            final transform = Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateY(angle);
            final bool showFront = angle <= math.pi / 2;

            return Transform(
              alignment: Alignment.center,
              transform: transform,
              child: Stack(
                children: [
                  _buildCardFace(
                    visible: showFront,
                    imagePath: widget.card.imagePath,
                  ),
                  Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(math.pi),
                    child: _buildCardFace(
                      visible: !showFront,
                      imagePath: widget.card.backImagePath,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSimpleCard(double height) {
    return Container(
      width: widget.width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(55), // 20% opacity
            blurRadius: 4,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          widget.card.imagePath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return _buildCardPlaceholder();
          },
        ),
      ),
    );
  }

  Widget _buildCardFace({required bool visible, required String imagePath}) {
    return IgnorePointer(
      ignoring: !visible,
      child: Opacity(
        opacity: visible ? 1.0 : 0.0,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(51), // 20% opacity
                blurRadius: 4,
                offset: const Offset(2, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return _buildCardPlaceholder();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardPlaceholder() {
    return Container(
      color: Colors.grey.shade300,
      child: Center(
        child: Text(
          widget.card.displayName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}