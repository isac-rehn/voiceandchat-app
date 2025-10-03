import 'package:flutter/material.dart';

class SocialButton extends StatelessWidget {
  final String assetPath;
  final VoidCallback? onTap;

  const SocialButton({
    Key? key,
    required this.assetPath,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double diameter = MediaQuery.of(context).size.width * 0.13;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          color: Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            // ignore: deprecated_member_use
            color: Colors.white.withOpacity(0.2),
            width: 1.0,
          ),
        ),
        child: Center(
          child: Image.asset(
            assetPath,
            width: diameter * 0.4,
            height: diameter * 0.4,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
