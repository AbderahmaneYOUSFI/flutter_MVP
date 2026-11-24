import 'package:cloud_firestore/cloud_firestore.dart';

class Activity {
  final String id;
  final String image;
  final String title;
  final String category;
  final String location;
  final int maxPeople;
  final double price;

  Activity({
    required this.id,
    required this.image,
    required this.title,
    required this.category,
    required this.location,
    required this.maxPeople,
    required this.price,
  });

  factory Activity.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Activity(
      id: doc.id,
      image: data['image'] ?? '',
      title: data['title'] ?? '',
      category: data['category'] ?? '',
      location: data['location'] ?? '',
      maxPeople: (data['maxPeople'] ?? 0) as int,
      price: ((data['price'] ?? 0) as num).toDouble(),
    );
  }
}
