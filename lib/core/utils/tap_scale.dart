import 'package:flutter/material.dart';

class TapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  const TapScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.85,
  });

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale>
    with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late AnimationController _bounceController;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: widget.scale, end: 1.06),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.06, end: 1.0),
        weight: 50,
      ),
    ]).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeOut,
    ));
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (widget.onTap != null) {
          setState(() => _isPressed = true);
        }
      },
      onTapUp: (_) {
        setState(() => _isPressed = false);
        _bounceController.forward(from: 0);
        widget.onTap?.call();
      },
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: AnimatedBuilder(
        animation: _bounceAnimation,
        builder: (context, child) {
          final scale = _isPressed
              ? widget.scale
              : (_bounceController.isAnimating
                  ? _bounceAnimation.value
                  : 1.0);

          return AnimatedContainer(
            duration: const Duration(milliseconds: 60),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: _isPressed
                  ? Border.all(
                      color: Colors.white.withOpacity(0.5),
                      width: 2,
                    )
                  : null,
            ),
            child: AnimatedScale(
              scale: scale,
              duration: const Duration(milliseconds: 60),
              child: child,
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}