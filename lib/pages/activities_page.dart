import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/activity.dart';
import '../widgets/activity_image.dart';
import 'activity_detail_page.dart';

class ActivitiesPage extends StatelessWidget {
  final String login;

  const ActivitiesPage({super.key, required this.login});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activités'), centerTitle: true),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('activities').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            debugPrint('Erreur chargement activités : ${snapshot.error}');
            return const Center(
              child: Text('Impossible de charger les activités'),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final activities = snapshot.data!.docs
              .map(Activity.fromFirestore)
              .toList();

          return ListView.builder(
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];
              return Card(
                child: ListTile(
                  leading: ActivityImage(
                    image: activity.image,
                    width: 70,
                    height: 70,
                  ),
                  title: Text(activity.title),
                  subtitle: Text(activity.location),
                  trailing: Text('${activity.price.toStringAsFixed(2)} €'),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          ActivityDetailPage(activity: activity, login: login),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
