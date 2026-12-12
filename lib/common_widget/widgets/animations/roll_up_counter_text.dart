import 'package:flutter/material.dart';

/// Reusable vertical odometer-style roll-up counter widget.
/// Slides digits upward cleanly when the count increments, and downward when
/// decrementing.
class RollUpCounterText extends StatefulWidget {
  const RollUpCounterText({
    super.key,
    required this.count,
    this.style,
    this.duration = const Duration(milliseconds: 240),
  });

  final int count;
  final TextStyle? style;
  final Duration duration;

  @override
  State<RollUpCounterText> createState() => _RollUpCounterTextState();
}

class _RollUpCounterTextState extends State<RollUpCounterText> {
  int _previousCount = 0;

  @override
  void initState() {
    super.initState();
    _previousCount = widget.count;
  }

  @override
  void didUpdateWidget(covariant RollUpCounterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      _previousCount = oldWidget.count;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncrement = widget.count >= _previousCount;

    return ClipRect(
      child: AnimatedSwitcher(
        duration: widget.duration,
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.center,
          children: [
            ...previousChildren,
            ?currentChild,
          ],
        ),
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey<int>(widget.count);
          final incomingBegin =
              isIncrement ? const Offset(0, 1.0) : const Offset(0, -1.0);
          final outgoingBegin =
              isIncrement ? const Offset(0, -1.0) : const Offset(0, 1.0);
          final tween = Tween<Offset>(
            begin: isIncoming ? incomingBegin : outgoingBegin,
            end: Offset.zero,
          );
          return SlideTransition(
            position: tween.animate(animation),
            child: FadeTransition(
              opacity: animation,
              child: child,
            ),
          );
        },
        child: Text(
          '${widget.count}',
          key: ValueKey<int>(widget.count),
          style: widget.style,
        ),
      ),
    );
  }
}
