import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../widgets/activity_image.dart';

class ActivityDetailPage extends StatelessWidget {
  final Activity activity;
  final String login;

  const ActivityDetailPage({
    super.key,
    required this.activity,
    required this.login,
  });

  Future<void> _addToCart(BuildContext context) async {
    try {
      // l'id de l'activité sert d'id dans le panier -> pas de doublon
      await FirebaseFirestore.instance
          .collection('users')
          .doc(login)
          .collection('cart')
          .doc(activity.id)
          .set({
            'image': activity.image,
            'title': activity.title,
            'location': activity.location,
            'price': activity.price,
          });
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Ajouté au panier')));
      }
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(activity.title),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ActivityImage(
            image: activity.image,
            width: double.infinity,
            height: 220,
          ),
          const SizedBox(height: 16),
          Text(
            activity.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text('Catégorie : ${activity.category}'),
          Text('Lieu : ${activity.location}'),
          Text('Nombre de personnes max : ${activity.maxPeople}'),
          Text('Prix : ${activity.price.toStringAsFixed(2)} €'),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
              ElevatedButton(
                onPressed: () => _addToCart(context),
                child: const Text('Ajouter au panier'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
