import 'package:flutter/foundation.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

/// Détecte la catégorie d'une activité à partir de son image.
///
/// ML Kit renvoie des labels en anglais (ex : "Ball", "Handbag", "Pizza").
/// On parcourt ces labels du plus sûr au moins sûr et on prend la première
/// catégorie qui correspond à un des mots-clés ci-dessous.
class CategoryDetector {
  static const Map<String, List<String>> _keywords = {
    'Sport': [
      'sport',
      'sports',
      'team',
      'stadium',
      'ball',
      'football',
      'soccer',
      'basketball',
      'tennis',
      'swimming',
      'surfing',
      'surfboard',
      'skiing',
      'ski',
      'snowboarding',
      'skateboard',
      'bicycle',
      'cycling',
      'racing',
      'running',
      'gym',
      'rafting',
      'climbing',
      'kayak',
      'helmet',
    ],
    'Shopping': [
      'shopping',
      'shop',
      'store',
      'mall',
      'market',
      'bag',
      'handbag',
      'clothing',
      'shoe',
      'jacket',
      'jeans',
      'dress',
      'sunglasses',
      'outerwear',
      'jewellery',
      'jewelry',
      'shelf',
    ],
    'Culture': [
      'museum',
      'statue',
      'sculpture',
      'painting',
      'art',
      'monument',
      'church',
      'temple',
      'castle',
      'concert',
      'musical',
      'theatre',
      'comics',
      'poster',
    ],
    'Nature': [
      'mountain',
      'beach',
      'lake',
      'forest',
      'tree',
      'sky',
      'flower',
      'river',
      'sea',
      'waterfall',
      'garden',
      'park',
      'plant',
      'cliff',
      'hiking',
    ],
    'Restauration': [
      'food',
      'cuisine',
      'dish',
      'restaurant',
      'pizza',
      'burger',
      'cheeseburger',
      'cake',
      'coffee',
      'wine',
      'drink',
      'meal',
      'bento',
      'fruit',
      'bread',
    ],
  };

  static Future<String> detect(String imagePath) async {
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.5),
    );

    try {
      final labels = await labeler.processImage(
        InputImage.fromFilePath(imagePath),
      );
      labels.sort((a, b) => b.confidence.compareTo(a.confidence));
      debugPrint(
        'Labels ML Kit : ${labels.map((l) => '${l.label} (${l.confidence.toStringAsFixed(2)})').join(', ')}',
      );

      for (final label in labels) {
        final words = label.label.toLowerCase().split(' ');
        for (final entry in _keywords.entries) {
          if (words.any(entry.value.contains)) return entry.key;
        }
      }
    } finally {
      labeler.close();
    }

    return 'Autre';
  }
}
