import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../widgets/activity_image.dart';

class CartPage extends StatelessWidget {
  final String login;

  const CartPage({super.key, required this.login});

  CollectionReference<Map<String, dynamic>> get _cart => FirebaseFirestore
      .instance
      .collection('users')
      .doc(login)
      .collection('cart');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panier'), centerTitle: true),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _cart.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Erreur chargement panier : ${snapshot.error}');
            return const Center(child: Text('Impossible de charger le panier'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final items = snapshot.data!.docs;
          double total = 0;
          for (final item in items) {
            total += ((item.data()['price'] ?? 0) as num).toDouble();
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index].data();
                    final price = ((item['price'] ?? 0) as num).toDouble();
                    return Card(
                      child: ListTile(
                        leading: ActivityImage(
                          image: item['image'] ?? '',
                          width: 70,
                          height: 70,
                        ),
                        title: Text(item['title'] ?? ''),
                        subtitle: Text(
                          '${item['location'] ?? ''}\n${price.toStringAsFixed(2)} €',
                        ),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => _cart.doc(items[index].id).delete(),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Total : ${total.toStringAsFixed(2)} €',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
