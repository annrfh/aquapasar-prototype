import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

abstract final class AppMotion {
  static const entranceDuration = Duration(milliseconds: 600);
  static const pressDuration = Duration(milliseconds: 110);
  static const fishCycle = Duration(seconds: 3);
  static const pulseHalfCycle = Duration(milliseconds: 900);
  static const plantCycle = Duration(seconds: 4);

  static bool isEnabled(BuildContext context) =>
      !MediaQuery.of(context).disableAnimations;
}

class Pulsing extends StatefulWidget {
  const Pulsing({super.key, required this.child, this.enabled = true});

  final Widget child;
  final bool enabled;

  @override
  State<Pulsing> createState() => _PulsingState();
}

class _PulsingState extends State<Pulsing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.pulseHalfCycle,
  );
  bool? _active;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant Pulsing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.enabled != widget.enabled) _syncAnimation();
  }

  void _syncAnimation() {
    final active = widget.enabled && AppMotion.isEnabled(context);
    if (_active == active) return;
    _active = active;
    if (active) {
      _controller.repeat(reverse: true);
    } else {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_active != true || !AppMotion.isEnabled(context)) {
      return widget.child;
    }
    final scale = Tween<double>(
      begin: 1,
      end: 1.045,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    return ScaleTransition(scale: scale, child: widget.child);
  }
}

class SwimmingFish extends StatefulWidget {
  const SwimmingFish({super.key, required this.child});

  final Widget child;

  @override
  State<SwimmingFish> createState() => _SwimmingFishState();
}

class _SwimmingFishState extends State<SwimmingFish>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.fishCycle,
  )..repeat();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  void _syncAnimation() {
    if (AppMotion.isEnabled(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.isEnabled(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final progress = _controller.value;
        return Transform.translate(
          offset: Offset(math.sin(progress * math.pi * 2) * 4, 0),
          child: CustomPaint(
            foregroundPainter: _BubblePainter(progress),
            child: child,
          ),
        );
      },
    );
  }
}

enum PlantMotionStyle { sway, breathe }

class PlantMotion extends StatefulWidget {
  const PlantMotion({super.key, required this.style, required this.child});

  final PlantMotionStyle style;
  final Widget child;

  @override
  State<PlantMotion> createState() => _PlantMotionState();
}

class _PlantMotionState extends State<PlantMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.plantCycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  void _syncAnimation() {
    if (AppMotion.isEnabled(context)) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.isEnabled(context)) return widget.child;
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final wave = math.sin(_controller.value * math.pi * 2);
        return switch (widget.style) {
          PlantMotionStyle.sway => Transform.rotate(
            alignment: Alignment.bottomCenter,
            angle: wave * 0.035,
            child: child,
          ),
          PlantMotionStyle.breathe => Transform.scale(
            alignment: Alignment.bottomCenter,
            scale: 1 + wave * 0.025,
            child: child,
          ),
        };
      },
    );
  }
}

class _BubblePainter extends CustomPainter {
  const _BubblePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    for (var index = 0; index < 3; index++) {
      final phase = (progress + index / 3) % 1;
      final alpha = math.sin(phase * math.pi) * 0.55;
      paint.color = const Color(0xFF75CFC1).withValues(alpha: alpha);
      canvas.drawCircle(
        Offset(
          size.width * (0.66 + index * 0.07),
          size.height * (0.68 - phase * 0.48),
        ),
        1.5 + index * 0.35,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) =>
      oldDelegate.progress != progress;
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
