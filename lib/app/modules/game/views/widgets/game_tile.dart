import 'package:flutter/material.dart';
import 'package:tictacinfini/app/data/models/tile_theme.dart';
import 'package:tictacinfini/app/core/widgets/neon_flicker.dart';

import 'package:sizer/sizer.dart';

class GameTile extends StatelessWidget {
  final String content;
  final bool isOldest;
  final bool isGameOver;
  final VoidCallback onTap;
  final TileTheme theme;

  const GameTile({
    super.key,
    required this.content,
    required this.isOldest,
    required this.isGameOver,
    required this.onTap,
    required this.theme,
  });
  @override
  Widget build(BuildContext context) {
    final isNeon = theme.soundPath.contains('neon');

    return GestureDetector(
      onTap: isGameOver || content.isNotEmpty ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.elasticOut,
        decoration: BoxDecoration(
          color: theme.backgroundImage != null ? Colors.transparent : theme.backgroundColor,
          borderRadius: theme.borderRadius,
          boxShadow: theme.boxShadow,
          border: theme.border,
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: isNeon ? Duration.zero : const Duration(milliseconds: 300),
            transitionBuilder: (child, animation) {
              switch (theme.vanishingType) {
                case VanishingType.scale:
                  return ScaleTransition(scale: animation, child: child);
                case VanishingType.blur:
                  return FadeTransition(opacity: animation, child: child); // Blur handled via opacity in simple impl
                case VanishingType.desaturate:
                  return FadeTransition(opacity: animation, child: child);
                case VanishingType.opacity:
                default:
                  return FadeTransition(opacity: animation, child: child);
              }
            },
            child: content.isEmpty
                ? const SizedBox.shrink()
                : _buildPiece(content),
          ),
        ),
      ),
    );
  }

  Widget _buildPiece(String piece) {
    final iconData = piece == 'X' ? theme.pieceXIcon : theme.pieceOIcon;
    final color = piece == 'X' ? theme.textColorX : theme.textColorO;
    
    double opacity = 1.0;
    if (isOldest) {
      opacity = 0.3;
    }

    Widget pieceWidget = Opacity(
      opacity: opacity,
      child: iconData is String
          ? Padding(
              padding: EdgeInsets.all(2.w),
              child: Image.asset(iconData),
            )
          : Icon(
              iconData as IconData,
              color: color,
              size: 35.sp,
            ),
    );


    // Add flicker effect for Neon theme
    if (theme.soundPath.contains('neon')) {
      pieceWidget = NeonFlicker(child: pieceWidget);
    }

    final isNeon = theme.soundPath.contains('neon');

    return AnimatedScale(
      key: ValueKey('${piece}_$isOldest'),
      duration: isNeon ? Duration.zero : const Duration(milliseconds: 500),
      scale: 1.0,
      curve: Curves.elasticOut,
      child: pieceWidget,
    );
  }
}
