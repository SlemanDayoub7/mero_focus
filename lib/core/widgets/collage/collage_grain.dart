import 'package:flutter/material.dart';

/// Static paper grain. Animating it would shimmer and tire the eye, so it is a
/// plain repeated image instead of a shader.
class CollageGrain extends StatelessWidget {
  const CollageGrain({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/collage/grain.png'),
            repeat: ImageRepeat.repeat,
            opacity: 0.55,
            filterQuality: FilterQuality.none,
          ),
        ),
      ),
    );
  }
}
