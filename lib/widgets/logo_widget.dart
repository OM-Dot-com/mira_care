import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

class LogoWidget extends StatelessWidget {
  final double iconSize;
  final double fontSize;
  final Color textColor;
  final Color iconColor;

  const LogoWidget({
    super.key,
    this.iconSize = 36,
    this.fontSize = 24,
    this.textColor = AppColors.darkText,
    this.iconColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.favorite, color: iconColor, size: iconSize),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            'Mitra Care',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
