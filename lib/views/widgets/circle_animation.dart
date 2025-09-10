import 'package:flutter/material.dart';

class CirlceAnimation extends StatefulWidget {
  final Widget child;
  const CirlceAnimation({super.key, required this.child});

  @override
  State<CirlceAnimation> createState() => _CirlceAnimationState();
}

class _CirlceAnimationState extends State<CirlceAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: 5000,
      ),
    );
    controller .forward();
    controller.repeat();
  }
  @override
  void dispose() {
    controller.dispose();
    super.dispose();

  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: Tween(begin: 0.0, end: 1.0).animate(controller),
      child: widget.child,
    );
  }
}
