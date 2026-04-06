import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';

enum LoadingType { edgeLoading, fillLoading }

class HoldableButton extends StatefulWidget {
  final double? width;
  final double? height;
  final Color buttonColor;
  final Color loadingColor;
  final double radius;
  final EdgeInsets padding;
  final Widget child;

  final int duration;
  final Duration tick;
  final Curve curve;
  final double loadingOpacity;
  final double startPoint;
  
  final bool enabled;
  final bool haptic;

  final bool resetAfterConfirm;
  final Duration? cooldown;

  final LoadingType loadingType;

  final VoidCallback? onCancel;
  final VoidCallback? onStart;
  final VoidCallback onConfirm;

   const HoldableButton({
    super.key,
    this.width,
    this.height,
    required this.buttonColor,
    required this.loadingColor,
    this.radius = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    required this.child,
    required this.duration,
    this.tick = const Duration(milliseconds: 50),
    this.curve = Curves.linear,
    this.loadingOpacity = 0.4,
    this.startPoint = 0.0,
    this.enabled = true,
    this.haptic = true,
    this.resetAfterConfirm = true,
    this.cooldown,
    required this.loadingType,
    required this.onConfirm,
    this.onCancel,
    this.onStart,
  });

  @override
  State<HoldableButton> createState() => _HoldableButtonState();
}

class _HoldableButtonState extends State<HoldableButton> {
  Timer? _timer;
  double progress = 0;
  bool coolingDown = false;

    void _startHold() {
    if (!widget.enabled || coolingDown) return;

    widget.onStart?.call();
    _timer?.cancel();

    _timer = Timer.periodic(widget.tick, (timer) {
      setState(() {
        progress += 1 / (widget.duration * 1000 / widget.tick.inMilliseconds);
        progress = progress.clamp(0.0, 1.0);

        if (progress >= 1) {
          timer.cancel();
          if (widget.haptic) HapticFeedback.mediumImpact();
          widget.onConfirm();

          if (widget.resetAfterConfirm) {
            progress = 0;
          }

          if (widget.cooldown != null) {
            coolingDown = true;
            Future.delayed(widget.cooldown!, () {
              if (mounted) setState(() => coolingDown = false);
            });
          }
        }
      });
    });
  }

   void _cancelHold() {
    if (!widget.enabled) return;
    _timer?.cancel();
    if (progress > widget.startPoint) {
      widget.onCancel?.call();
    }
    setState(() => progress = widget.startPoint);
  }

  @override
Widget build(BuildContext context) {
  return GestureDetector(
    onLongPressStart: (_) => _startHold(),
    onLongPressEnd: (_) => _cancelHold(),
    child: Opacity(
      opacity: widget.enabled ? 1 : 0.5,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: widget.width,
            height: widget.height,
            padding: widget.padding,
            decoration: BoxDecoration(
              color: widget.buttonColor,
              borderRadius: BorderRadius.circular(widget.radius),
            ),
            child: widget.child,
          ),

          if (widget.loadingType == LoadingType.fillLoading)
            ClipRRect(
              borderRadius: BorderRadius.circular(widget.radius),
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: Curves.linear.transform(progress),
                child: Container(
                  width: widget.width ?? double.infinity,
                  height: widget.height ?? double.infinity,
                  color: widget.loadingColor.withOpacity(widget.loadingOpacity),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

}
