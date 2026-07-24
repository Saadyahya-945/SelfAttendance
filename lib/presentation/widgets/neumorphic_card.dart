import 'package:flutter/material.dart';
import 'package:self_attendance/core/theme/app_colors.dart';
import 'package:self_attendance/core/theme/app_theme.dart';

class NeumorphicCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final bool glowing;
  final Color? glowColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const NeumorphicCard({
    super.key,
    required this.child,
    this.radius = 24,
    this.glowing = false,
    this.glowColor,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding,
        decoration: AppTheme.neumorphicCard(
          glowing: glowing,
          glowColor: glowColor,
          radius: radius,
          isDark: isDark,
        ),
        child: child,
      ),
    );
  }
}

class AnimatedNeumorphicCard extends StatefulWidget {
  final Widget child;
  final double radius;
  final bool glowing;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  const AnimatedNeumorphicCard({
    super.key,
    required this.child,
    this.radius = 24,
    this.glowing = false,
    this.padding = const EdgeInsets.all(20),
    this.margin,
    this.onTap,
  });

  @override
  State<AnimatedNeumorphicCard> createState() => _AnimatedNeumorphicCardState();
}

class _AnimatedNeumorphicCardState extends State<AnimatedNeumorphicCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.97).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _onTapUp(_) {
    setState(() => _isPressed = false);
    _controller.reverse();
    widget.onTap?.call();
  }

  void _onTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          margin: widget.margin,
          padding: widget.padding,
          decoration: AppTheme.neumorphicCard(
            glowing: widget.glowing || _isPressed,
            radius: widget.radius,
            isDark: isDark,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
