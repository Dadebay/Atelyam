import 'package:flutter/material.dart';

class ConnectionCheckImageCard extends StatelessWidget {
  final String image;

  const ConnectionCheckImageCard({required this.image, super.key});
  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: const Color(0x33092104),
              spreadRadius: 0,
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
          borderRadius: BorderRadius.circular(22),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Image(
            image: AssetImage(image),
            fit: BoxFit.cover,
            gaplessPlayback: true, // Smooth image transitions
            filterQuality: FilterQuality.low, // Faster rendering
          ),
        ),
      ),
    );
  }
}
