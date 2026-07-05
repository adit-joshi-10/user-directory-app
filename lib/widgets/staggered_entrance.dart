import 'package:flutter/material.dart';

/// Wraps a list item with a one-time fade + slide-up entrance animation.
///
/// The delay is staggered by index (capped), so items cascade in rather
/// than all popping at once. [alreadyEntered]/[onEntered] are optional —
/// pass them if you want to track per-item state (e.g. so an item doesn't
/// replay its animation every time it scrolls back into view); otherwise
/// it just always plays once per widget lifetime, which is fine for most
/// lists.
class StaggeredEntrance extends StatefulWidget {
  final Widget child;
  final int index;
  final bool alreadyEntered;
  final VoidCallback? onEntered;

  const StaggeredEntrance({
    super.key,
    required this.child,
    required this.index,
    this.alreadyEntered = false,
    this.onEntered,
  });

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    if (widget.alreadyEntered) {
      _controller = AnimationController(vsync: this, value: 1.0, duration: Duration.zero);
    } else {
      _controller = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 420),
      );

      final cappedIndex = widget.index.clamp(0, 10);
      final delay = Duration(milliseconds: 45 * cappedIndex);

      Future.delayed(delay, () {
        if (mounted) {
          _controller.forward();
          widget.onEntered?.call();
        }
      });
    }

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}