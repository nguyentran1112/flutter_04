import 'dart:ui';
import 'package:flutter/material.dart';

class CommonTextFormField extends StatelessWidget {
  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final TextInputType keyboardType;
  final double borderRadius;
  final double height;
  final Color? textColor;
  final Color? hintColor;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final InputDecoration? decoration;

  const CommonTextFormField({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.borderRadius = 16,
    this.height = 56,
    this.textColor,
    this.hintColor,
    this.validator,
    this.onChanged,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {


    final effectiveTextColor = Colors.black;

    final effectiveHintColor = Colors.black;

    return SizedBox(
      height: height,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            // Lớp nền blur
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(
                    color: Colors.black.withOpacity(0.3),
                    width: 1.2,
                  ),
                ),
              ),
            ),

            // TextFormField
            TextFormField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              validator: validator,
              onChanged: onChanged,
              style: TextStyle(
                color: effectiveTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: decoration ??
                  InputDecoration(
                    labelText: labelText,
                    labelStyle: TextStyle(
                      color: effectiveHintColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    hintText: hintText,
                    hintStyle: TextStyle(
                      color: effectiveHintColor,
                      fontSize: 14,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
