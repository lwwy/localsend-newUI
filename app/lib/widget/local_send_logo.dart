import 'package:flutter/material.dart';
import 'package:localsend_app/gen/assets.gen.dart';

class LocalSendLogo extends StatelessWidget {
  final bool withText;
  final double size;
  final double textSize;
  final double spacing;

  const LocalSendLogo({
    required this.withText,
    this.size = 200,
    this.textSize = 36,
    this.spacing = 0,
  });

  @override
  Widget build(BuildContext context) {
    final logo = ColorFiltered(
      colorFilter: ColorFilter.mode(
        Theme.of(context).colorScheme.primary,
        BlendMode.srcATop,
      ),
      child: Assets.img.logo512.image(
        width: size,
        height: size,
      ),
    );

    if (withText) {
      return Column(
        children: [
          logo,
          if (spacing > 0) SizedBox(height: spacing),
          Text(
            'LocalSend',
            style: TextStyle(fontSize: textSize, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ],
      );
    } else {
      return logo;
    }
  }
}
