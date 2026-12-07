import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class LogoWidget extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final Color textColor;

  const LogoWidget({
    super.key,
    this.iconSize = 36,
    this.fontSize = 22,
    this.textColor = AppColors.darkText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Official DNM Care Icon representation (Purple rounded square with family heart symbol)
        Container(
          width: iconSize + 10,
          height: iconSize + 10,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.25),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Two people silhouettes
              Icon(Icons.people, color: Colors.white, size: iconSize * 0.62),
              // Center small red/secondary heart
              const Positioned(
                bottom: 8,
                child: Icon(Icons.favorite, color: AppColors.rose, size: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DNM Care',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'DAD N MOM CARE',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.greyText,
                  fontSize: fontSize * 0.42,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
