import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/all_colors.dart';

class CustomText extends StatelessWidget {
  final String text;
  final double fontSize;
  final FontWeight fontWeight;
  final Color textColor;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow overflow;
  final TextDecoration textDecoration;
  final EdgeInsetsGeometry? padding;
  final double letterSpacing;
  final double wordSpacing;
  final TextStyle? style; // User custom style

  const CustomText({
    super.key,
    required this.text,
    this.fontSize = 14.0,
    this.fontWeight = FontWeight.normal,
    this.textColor = AllColors.pTextColor,
    this.textAlign = TextAlign.left,
    this.maxLines,
    this.overflow = TextOverflow.ellipsis,
    this.textDecoration = TextDecoration.none,
    this.padding,
    this.letterSpacing = 0.0,
    this.wordSpacing = 0.0,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    // Use Flutter's default TextStyle instead of Google Fonts
    TextStyle baseStyle = TextStyle(
      fontSize: fontSize.sp, // Responsive font size using ScreenUtil
      fontWeight: fontWeight,
      color: textColor,
      decoration: textDecoration,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
    );

    final TextStyle effectiveStyle = style ?? baseStyle;

    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Text(
        text,
        style: effectiveStyle,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: maxLines == null ? null : overflow,
      ),
    );
  }
}
