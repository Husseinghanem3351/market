import 'package:flutter/material.dart';

class Separator extends StatelessWidget {
  const Separator({super.key});

  @override
  Widget build(BuildContext context) {
    return  Container(
      height: 2,
      color: Colors.grey.withValues(
        alpha: 0.1,
      ),
    );
  }
}
