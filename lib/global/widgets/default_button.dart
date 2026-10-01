import 'package:flutter/material.dart';

class DefaultButton extends StatelessWidget {
  final Object? textBtn;
  final Widget? btn;
  final Color? color;
  final void Function()? onPressed;
  final TextStyle? textStyle;
  final double? paddingContent;
  final double? width;
  final double? opacity;
  final Color? spColor;
  final ShapeBorder? shapeBorder;

  const DefaultButton({
    super.key,
    this.textBtn,
    this.btn,
    this.color,
    required this.onPressed,
    this.textStyle,
    this.paddingContent,
    this.width,
    this.opacity,
    this.spColor,
    this.shapeBorder,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: Container(
        width: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: color,
        ),
        child: MaterialButton(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          onPressed: onPressed,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: paddingContent ?? 10.0),
            child: mainBtn(context),
          ),
        ),
      ),
    );
  }

  Widget mainBtn(context) {
    if (textBtn != null) {
      return Text(
        '$textBtn',
        textAlign: TextAlign.center,
        style: textStyle ?? Theme.of(context).textTheme.bodySmall,
      );
    } else {
      return btn!;
    }
  }
}
