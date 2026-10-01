import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DefaultFormField extends StatelessWidget {
  final int? maxLines;
  final String? hintText;
  final String? labelText;
  final Text? labelWidget;
  final Text? hintWidget;
  final Widget? prefix;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final TextEditingController controller;
  final void Function(String)? onFieldSubmitted;
  final void Function(String)? onChanged;
  final TextInputType? textInputType;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? formatters;
  final bool? obscureText;
  final bool? autoFocus;
  final bool? readOnly;
  final Color? textColor;
  final TextStyle? style;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? hintStyle;

  const DefaultFormField({
    super.key,
    this.obscureText,
    this.readOnly,
    this.textColor,
    this.style,
    this.contentPadding,
    this.hintStyle,
    this.maxLines,
    this.hintText,
    this.labelText,
    this.labelWidget,
    this.hintWidget,
    this.prefix,
    this.suffix,
    this.validator,
    required this.controller,
    this.onFieldSubmitted,
    this.textInputType,
    this.textInputAction,
    this.onChanged,
    this.focusNode,
    this.formatters,
    this.autoFocus,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle effectiveStyle = style ??
        TextStyle(
          color: textColor ?? Colors.black,
          fontSize: 14,
        );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: TextFormField(
        style: effectiveStyle,
        enableInteractiveSelection: true,
        autofocus: autoFocus ?? false,
        focusNode: focusNode,
        onChanged: onChanged,
        readOnly: readOnly ?? false,
        onFieldSubmitted: onFieldSubmitted,
        keyboardType: textInputType ?? TextInputType.name,
        textInputAction: textInputAction ?? TextInputAction.done,
        controller: controller,
        validator: validator,
        maxLines: maxLines,
        inputFormatters: formatters,
        decoration: InputDecoration(
          isDense: true,
          contentPadding: contentPadding ??
              const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          hintText: hintText,
          hintStyle: hintStyle ??
              TextStyle(
                color: (effectiveStyle.color ?? Colors.grey).withValues(alpha: 0.6),
                fontSize: 13,
              ),
          labelText: labelText,
          labelStyle: TextStyle(
            color: (effectiveStyle.color ?? Colors.grey).withValues(alpha: 0.8),
          ),
          label: labelWidget,
          suffixIcon: suffix,
          prefixIcon: prefix,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: Colors.grey,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: (effectiveStyle.color ?? Colors.grey).withValues(alpha: 0.5),
            ),
          ),
        ),
        obscureText: obscureText ?? false,
      ),
    );
  }
}
