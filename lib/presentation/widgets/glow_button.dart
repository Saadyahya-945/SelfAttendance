import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:self_attendance/core/theme/app_colors.dart';

class GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leadingWidget;
  final bool isLoading;
  final Color? backgroundColor;
  final Color? textColor;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double fontSize;
  final bool outlined;

  const GlowButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.leadingWidget,
    this.isLoading = false,
    this.backgroundColor,
    this.textColor,
    this.width,
    this.padding,
    this.fontSize = 15,
    this.outlined = false,
  });

  @override
  State<GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<GlowButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _glowAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ?? AppColors.primary;
    final fg = widget.textColor ?? AppColors.background;

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _glowAnim,
        builder: (context, child) {
          return Container(
            width: widget.width,
            padding: widget.padding ??
                const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            decoration: BoxDecoration(
              gradient: widget.outlined
                  ? null
                  : LinearGradient(
                      colors: [Color.lerp(bg, Colors.white, 0.1)!, bg],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
              color: widget.outlined ? Colors.transparent : null,
              border: widget.outlined
                  ? Border.all(color: AppColors.primary, width: 1.5)
                  : null,
              borderRadius: BorderRadius.circular(50),
              boxShadow: widget.outlined
                  ? null
                  : [
                      BoxShadow(
                        color: bg.withValues(alpha: 0.3 + (_glowAnim.value * 0.3)),
                        blurRadius: 12 + (_glowAnim.value * 12),
                        spreadRadius: _glowAnim.value * 2,
                      ),
                    ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading) ...[
                  SizedBox(
                    width: 18, height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  ),
                  const SizedBox(width: 10),
                ] else if (widget.leadingWidget != null) ...[
                  widget.leadingWidget!,
                  const SizedBox(width: 10),
                ] else if (widget.icon != null) ...[
                  Icon(widget.icon, color: fg, size: 20),
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: GoogleFonts.poppins(
                    color: widget.outlined ? AppColors.primary : fg,
                    fontSize: widget.fontSize,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
