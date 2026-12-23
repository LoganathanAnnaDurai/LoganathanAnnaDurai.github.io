import 'package:flutter/material.dart';

import '../app_theme.dart';

class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.controller,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 28,
  });

  final ScrollController controller;
  final Widget child;
  final Duration delay;
  final double offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  late final Animation<double> _curve;
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this, duration: const Duration(milliseconds: 780));
    _curve = CurvedAnimation(parent: _animation, curve: Curves.easeOutCubic);
    widget.controller.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    Future<void>.delayed(const Duration(milliseconds: 1400), _forceShow);
  }

  @override
  void didUpdateWidget(covariant Reveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_check);
      widget.controller.addListener(_check);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_check);
    _animation.dispose();
    super.dispose();
  }

  void _forceShow() {
    if (_shown || !mounted) return;
    _shown = true;
    _animation.forward();
  }

  void _check() {
    if (_shown || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
      return;
    }
    final dy = box.localToGlobal(Offset.zero).dy;
    final limit = MediaQuery.sizeOf(context).height * 0.92;
    if (dy < limit) {
      _shown = true;
      Future<void>.delayed(widget.delay, () {
        if (mounted) _animation.forward();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        return Opacity(
          opacity: _curve.value,
          child: Transform.translate(
            offset: Offset(0, widget.offset * (1 - _curve.value)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

class HoverLift extends StatefulWidget {
  const HoverLift({super.key, required this.child, this.radius = 20});

  final Widget child;
  final double radius;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hover ? -6 : 0, 0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(widget.radius),
          boxShadow: _hover
              ? [
                  BoxShadow(
                    color: Palette.of(context).accent.withValues(alpha: 0.22),
                    blurRadius: 28,
                    offset: const Offset(0, 16),
                  ),
                ]
              : const [],
        ),
        child: widget.child,
      ),
    );
  }
}
