import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/category_detector.dart';
import '../widgets/activity_image.dart';

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({super.key});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _locationController = TextEditingController();
  final _maxPeopleController = TextEditingController();
  final _priceController = TextEditingController();

  // image encodée en base64 (stockée directement dans Firestore)
  String? _image;

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _locationController.dispose();
    _maxPeopleController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    // image réduite pour rester sous la limite de 1 Mo d'un document Firestore
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 70,
    );
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _image = base64Encode(bytes);
      _categoryController.text = 'Analyse en cours...';
    });

    try {
      final category = await CategoryDetector.detect(picked.path);
      setState(() => _categoryController.text = category);
    } catch (e) {
      debugPrint('Erreur détection catégorie : $e');
      setState(() => _categoryController.text = 'Autre');
    }
  }

  Future<void> _save() async {
    if (_image == null ||
        _categoryController.text == 'Analyse en cours...' ||
        _titleController.text.isEmpty ||
        _locationController.text.isEmpty ||
        _maxPeopleController.text.isEmpty ||
        _priceController.text.isEmpty) {
      debugPrint('Ajout activité : formulaire incomplet');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('activities').add({
        'image': _image,
        'title': _titleController.text,
        'category': _categoryController.text,
        'location': _locationController.text,
        'maxPeople': int.parse(_maxPeopleController.text),
        'price': int.parse(_priceController.text),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur ajout activité : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle activité'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GestureDetector(
            onTap: _pickImage,
            child: _image == null
                ? Container(
                    height: 180,
                    color: Colors.grey.shade300,
                    child: const Center(child: Text('Choisir une image')),
                  )
                : ActivityImage(
                    image: _image!,
                    width: double.infinity,
                    height: 180,
                  ),
          ),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Titre'),
          ),
          TextField(
            controller: _categoryController,
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Catégorie'),
          ),
          TextField(
            controller: _locationController,
            decoration: const InputDecoration(labelText: 'Lieu'),
          ),
          TextField(
            controller: _maxPeopleController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Nombre de personnes maximum',
            ),
          ),
          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Prix'),
          ),
          const SizedBox(height: 16),
          Center(
            child: ElevatedButton(
              onPressed: _save,
              child: const Text('Valider'),
            ),
          ),
        ],
      ),
    );
  }
}
