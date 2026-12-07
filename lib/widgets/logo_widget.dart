import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class LogoWidget extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final Color textColor;

  const LogoWidget({
    super.key,
    this.iconSize = 34,
    this.fontSize = 22,
    this.textColor = AppColors.darkText,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: iconSize + 12,
          height: iconSize + 12,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(Icons.favorite, color: AppColors.secondary, size: 22),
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
                'Dad N Mom Care',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.secondary,
                  fontSize: fontSize * 0.45,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
