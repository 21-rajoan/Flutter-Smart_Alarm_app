import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_colors.dart';
import 'package:flutter_onboarding_alarm_app/constants/all_paddings.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../constants/all_enum.dart';
import 'custom_text.dart';

class CustomButton extends StatelessWidget {
  final String? text;
  final IconData? icon;
  final String? imagePath;
  final ImageType imageType;
  final VoidCallback onPressed;

  final double fontSize;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color textColor;
  final Color backgroundColor;
  final FontWeight fontWeight;
  final double? width;
  final double? height;
  final Color? iconColor;
  final double? iconSize;

  /// **New property**: Controls alignment of the entire content
  /// Default is [MainAxisAlignment.center]
  final MainAxisAlignment contentAlignment;

  final IconData? trailingIcon;
  final Widget? trailingWidget;
  final bool? borderSide;

  const CustomButton({
    super.key,
    this.text,
    this.icon,
    this.imagePath,
    this.imageType = ImageType.asset,
    required this.onPressed,
    this.fontSize = 14,
    this.borderRadius = 12,
    this.padding,
    this.textColor = Colors.white,
    this.backgroundColor = AllColors.pButtonColor,
    this.fontWeight = FontWeight.w500,
    this.width,
    this.height,
    this.iconColor,
    this.iconSize,
    this.contentAlignment = MainAxisAlignment.center, // default middle
    this.trailingIcon,
    this.trailingWidget,
    this.borderSide = false,
  });

  Widget _buildImage() {
    if (imagePath == null) return const SizedBox.shrink();
    switch (imageType) {
      case ImageType.asset:
        return Image.asset(
          imagePath!,
          width: fontSize.sp + 6,
          height: fontSize.sp + 6,
          fit: BoxFit.contain,
        );
      case ImageType.svg:
        return SvgPicture.asset(
          imagePath!,
          width: fontSize.sp + 6,
          height: fontSize.sp + 6,
          fit: BoxFit.contain,
        );
      case ImageType.network:
        return Image.network(
          imagePath!,
          width: fontSize.sp + 6,
          height: fontSize.sp + 6,
          fit: BoxFit.contain,
        );
      case ImageType.file:
        return Image.file(
          File(imagePath!),
          width: fontSize.sp + 6,
          height: fontSize.sp + 6,
          fit: BoxFit.contain,
        );
    }
  }

  Widget _buildTrailing() {
    if (trailingWidget != null) {
      return Padding(
        padding: EdgeInsets.only(left: 8.w),
        child: trailingWidget!,
      );
    } else if (trailingIcon != null) {
      return Padding(
        padding: EdgeInsets.only(left: 8.w),
        child: Icon(
          trailingIcon,
          color: iconColor ?? textColor,
          size: iconSize ?? fontSize.sp,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    double hgt = MediaQuery.of(context).size.height;
    final effectivePadding = padding ??
        EdgeInsets.symmetric(
          horizontal: AllPaddings.hPadding,
          vertical: AllPaddings.vPadding,
        );

    return SizedBox(
      width: width?.w,
      height: height?.h ?? hgt*.06,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          minimumSize: Size(
            width != null ? width!.w : 0,
            height != null ? height!.h : 0,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius.r),
            side: borderSide!
                ? BorderSide(color: AllColors.whiteColor.withOpacity(.3))
                : BorderSide.none,
          ),
          padding: effectivePadding,
        ),
        child: Row(
          mainAxisAlignment: contentAlignment, // <-- Controlled here
          mainAxisSize: MainAxisSize.max,
          children: [
            if (imagePath != null)
              Padding(
                padding: EdgeInsets.only(
                  right: (text != null || icon != null) ? 8.w : 0,
                ),
                child: _buildImage(),
              ),
            if (icon != null)
              Padding(
                padding: EdgeInsets.only(right: text != null ? 8.w : 0),
                child: Icon(
                  icon,
                  color: iconColor ?? textColor,
                  size: iconSize ?? fontSize.sp,
                ),
              ),
            if (text != null)
              CustomText(
                text: text!,
                fontSize: fontSize,
                fontWeight: fontWeight,
                textColor: textColor,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            _buildTrailing(),
          ],
        ),
      ),
    );
  }
}
