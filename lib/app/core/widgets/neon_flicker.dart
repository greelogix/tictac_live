import 'package:flutter/material.dart';

class NeonFlicker extends StatefulWidget {
  final Widget child;
  final bool repeat;
  const NeonFlicker({super.key, required this.child, this.repeat = false});

  @override
  State<NeonFlicker> createState() => _NeonFlickerState();
}

class _NeonFlickerState extends State<NeonFlicker> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.repeat ? const Duration(milliseconds: 4800) : const Duration(milliseconds: 800),
    );

    _opacity = TweenSequence<double>([
      // Flicker sequence (lasts ~800ms if repeat=true, or 800ms if repeat=false)
      TweenSequenceItem(tween: ConstantTween<double>(0.0), weight: widget.repeat ? 125 : 10),
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: widget.repeat ? 75 : 5),
      TweenSequenceItem(tween: ConstantTween<double>(0.0), weight: widget.repeat ? 75 : 5),
      TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: widget.repeat ? 125 : 10),
      TweenSequenceItem(tween: ConstantTween<double>(0.2), weight: widget.repeat ? 75 : 5),
      TweenSequenceItem(tween: ConstantTween<double>(0.8), weight: widget.repeat ? 75 : 5),
      TweenSequenceItem(tween: Tween<double>(begin: 0.2, end: 1.0), weight: widget.repeat ? 250 : 60),
      
      // If repeating, add a long steady period (4000ms)
      if (widget.repeat) 
        TweenSequenceItem(tween: ConstantTween<double>(1.0), weight: 4000),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    if (widget.repeat) {
      _controller.repeat();
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
