import 'package:flutter/material.dart';

class ActivityImage extends StatelessWidget {
  final String image;
  final double width;
  final double height;

  const ActivityImage({
    super.key,
    required this.image,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      image,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => SizedBox(
        width: width,
        height: height,
        child: const Icon(Icons.image_not_supported),
      ),
    );
  }
}
