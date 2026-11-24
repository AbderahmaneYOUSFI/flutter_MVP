import 'dart:convert';

import 'package:flutter/material.dart';

/// Affiche l'image d'une activité.
/// Les activités créées à la main ont une URL, celles ajoutées depuis
/// l'application (US#6) ont une image en base64.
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
    Widget placeholder(BuildContext context, Object error, StackTrace? stack) =>
        SizedBox(
          width: width,
          height: height,
          child: const Icon(Icons.image_not_supported),
        );

    if (image.startsWith('http')) {
      return Image.network(
        image,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: placeholder,
      );
    }

    try {
      return Image.memory(
        base64Decode(image),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: placeholder,
      );
    } catch (e) {
      return placeholder(context, e, null);
    }
  }
}
