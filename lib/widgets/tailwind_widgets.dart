import 'package:flutter/material.dart';
import '../theme/tailwind_theme.dart';

class TailwindContainer extends StatelessWidget {
  final Widget child;
  final String? bgColor;
  final String? textColor;
  final String? borderColor;
  final String? shadow;
  final String? borderRadius;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final double? width;
  final double? height;
  final BoxDecoration? decoration;

  const TailwindContainer({
    Key? key,
    required this.child,
    this.bgColor,
    this.textColor,
    this.borderColor,
    this.shadow,
    this.borderRadius,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.decoration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: decoration ?? BoxDecoration(
        color: bgColor != null ? TailwindTheme.getColor(bgColor!) : null,
        borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : null,
        border: borderColor != null ? Border.all(color: TailwindTheme.getColor(borderColor!)) : null,
        boxShadow: shadow != null ? TailwindTheme.getShadow(shadow!) : null,
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          color: textColor != null ? TailwindTheme.getColor(textColor!) : null,
        ),
        child: child,
      ),
    );
  }
}

class TailwindText extends StatelessWidget {
  final String text;
  final String? textSize;
  final String? textColor;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const TailwindText(
    this.text, {
    Key? key,
    this.textSize,
    this.textColor,
    this.fontWeight,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TailwindTheme.getTextStyle(textSize ?? 'base').copyWith(
        color: textColor != null ? TailwindTheme.getColor(textColor!) : null,
        fontWeight: fontWeight,
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

class TailwindButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final String? bgColor;
  final String? textColor;
  final String? borderColor;
  final String? borderRadius;
  final String? shadow;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final bool isLoading;

  const TailwindButton({
    Key? key,
    required this.text,
    this.onPressed,
    this.bgColor,
    this.textColor,
    this.borderColor,
    this.borderRadius,
    this.shadow,
    this.padding,
    this.width,
    this.height,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor != null ? TailwindTheme.getColor(bgColor!) : null,
          foregroundColor: textColor != null ? TailwindTheme.getColor(textColor!) : null,
          side: borderColor != null ? BorderSide(color: TailwindTheme.getColor(borderColor!)) : null,
          shape: RoundedRectangleBorder(
            borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : BorderRadius.circular(6),
          ),
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    textColor != null ? TailwindTheme.getColor(textColor!) : Colors.white,
                  ),
                ),
              )
            : TailwindText(
                text,
                textColor: textColor,
                fontWeight: FontWeight.w500,
              ),
      ),
    );
  }
}

class TailwindCard extends StatelessWidget {
  final Widget child;
  final String? bgColor;
  final String? shadow;
  final String? borderRadius;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;

  const TailwindCard({
    Key? key,
    required this.child,
    this.bgColor,
    this.shadow,
    this.borderRadius,
    this.padding,
    this.margin,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget card = Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor != null ? TailwindTheme.getColor(bgColor!) : Colors.white,
        borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : BorderRadius.circular(8),
        boxShadow: shadow != null ? TailwindTheme.getShadow(shadow!) : TailwindTheme.getShadow('default'),
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : BorderRadius.circular(8),
        child: card,
      );
    }

    return card;
  }
}

class TailwindInput extends StatelessWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final String? bgColor;
  final String? borderColor;
  final String? borderRadius;
  final EdgeInsets? padding;

  const TailwindInput({
    Key? key,
    this.label,
    this.hint,
    this.controller,
    this.validator,
    this.obscureText = false,
    this.keyboardType,
    this.prefixIcon,
    this.suffixIcon,
    this.bgColor,
    this.borderColor,
    this.borderRadius,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          TailwindText(
            label!,
            textSize: 'sm',
            textColor: 'gray-700',
            fontWeight: FontWeight.w500,
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: bgColor != null ? TailwindTheme.getColor(bgColor!) : TailwindTheme.getColor('gray-50'),
            border: OutlineInputBorder(
              borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : BorderRadius.circular(6),
              borderSide: BorderSide(
                color: borderColor != null ? TailwindTheme.getColor(borderColor!) : TailwindTheme.getColor('gray-300'),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : BorderRadius.circular(6),
              borderSide: BorderSide(
                color: borderColor != null ? TailwindTheme.getColor(borderColor!) : TailwindTheme.getColor('gray-300'),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: borderRadius != null ? TailwindTheme.getBorderRadius(borderRadius!) : BorderRadius.circular(6),
              borderSide: BorderSide(
                color: TailwindTheme.getColor('blue-500'),
                width: 2,
              ),
            ),
            contentPadding: padding ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          ),
        ),
      ],
    );
  }
}

class TailwindSpacing extends StatelessWidget {
  final double height;
  final double? width;

  const TailwindSpacing({
    Key? key,
    required this.height,
    this.width,
  }) : super(key: key);

  const TailwindSpacing.h4({Key? key}) : this(key: key, height: 16);
  const TailwindSpacing.h8({Key? key}) : this(key: key, height: 32);
  const TailwindSpacing.h12({Key? key}) : this(key: key, height: 48);
  const TailwindSpacing.h16({Key? key}) : this(key: key, height: 64);
  const TailwindSpacing.h20({Key? key}) : this(key: key, height: 80);
  const TailwindSpacing.h24({Key? key}) : this(key: key, height: 96);

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: height, width: width);
  }
}
