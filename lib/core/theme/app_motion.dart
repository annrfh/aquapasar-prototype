import 'dart:async';

import 'package:material_ui/material_ui.dart';

abstract final class AppMotion {
  static const entranceDuration = Duration(milliseconds: 600);
  static const pressDuration = Duration(milliseconds: 110);

  static bool isEnabled(BuildContext context) =>
      !MediaQuery.of(context).disableAnimations;
}

class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    required this.index,
    required this.count,
  });

  final Widget child;
  final int index;
  final int count;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> {
  Timer? _timer;
  bool _visible = false;
  bool? _animationsEnabled;

  Duration get _delay {
    if (widget.count <= 1) return Duration.zero;
    final lastDelay = AppMotion.entranceDuration.inMilliseconds * 0.35;
    return Duration(
      milliseconds: (lastDelay * widget.index / (widget.count - 1)).round(),
    );
  }

  Duration get _duration {
    final duration = AppMotion.entranceDuration.inMilliseconds;
    return Duration(milliseconds: duration - _delay.inMilliseconds);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = AppMotion.isEnabled(context);
    if (_animationsEnabled != enabled) {
      _animationsEnabled = enabled;
      _startEntrance(enabled);
    }
  }

  @override
  void didUpdateWidget(covariant StaggeredEntrance oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index || oldWidget.count != widget.count) {
      _startEntrance(_animationsEnabled ?? AppMotion.isEnabled(context));
    }
  }

  void _startEntrance(bool enabled) {
    _timer?.cancel();
    if (!enabled) {
      _visible = true;
      return;
    }
    _visible = false;
    _timer = Timer(_delay, () {
      if (mounted) setState(() => _visible = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.isEnabled(context)) return widget.child;

    return AnimatedOpacity(
      opacity: _visible ? 1 : 0,
      duration: _duration,
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _visible ? Offset.zero : const Offset(0, 0.035),
        duration: _duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
