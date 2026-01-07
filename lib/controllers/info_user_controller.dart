import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart'; // RIMOSSO STORAGE
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class InfoUserController extends ChangeNotifier {
  final nomeController = TextEditingController();
  final cognomeController = TextEditingController();
  final emailController = TextEditingController();
  final telefonoController = TextEditingController();
  final dataNascitaController = TextEditingController();
  final cittaController = TextEditingController();

  File? _imageFile;
  File? get imageFile => _imageFile;

  String? _base64Image; // Cambiato da photoUrl a base64
  String? get base64Image => _base64Image;

  final List<TextEditingController> _disposables = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isEditing = false;
  bool get isEditing => _isEditing;

  InfoUserController() {
    _disposables.addAll([
      nomeController,
      cognomeController,
      emailController,
      telefonoController,
      cittaController,
      dataNascitaController
    ]);
  }

  void toggleEdit() {
    _isEditing = !_isEditing;
    notifyListeners();
  }

  @override
  void dispose() {
    for (var controller in _disposables) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> loadUserData() async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          
          nomeController.text = data['nome'] ?? '';
          cognomeController.text = data['cognome'] ?? '';
          emailController.text = data['email'] ?? user.email ?? '';
          telefonoController.text = data['telefono'] ?? '';
          dataNascitaController.text = data['dataNascita'] ?? '';
          cittaController.text = data['citta'] ?? '';
          _base64Image = data['base64Image']; // Leggi la stringa Base64
        } 
      } 
    } catch (e) {
      debugPrint("--- DEBUG: EXCEPTION during loadUserData: $e");
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> saveUserData() async {
    _setLoading(true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        
        // Se c'è una nuova immagine, convertila in Base64
        if (_imageFile != null) {
          final bytes = await _imageFile!.readAsBytes();
          _base64Image = base64Encode(bytes);
          
          // Nota: Non possiamo aggiornare user.updatePhotoURL() con base64 perché accetta solo URL validi.
          // Quindi l'immagine si vedrà nel profilo dell'app ma non in altri servizi Firebase auth standard.
        }

        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({
          'nome': nomeController.text.trim(),
          'cognome': cognomeController.text.trim(),
          'telefono': telefonoController.text.trim(),
          'dataNascita': dataNascitaController.text.trim(),
          'citta': cittaController.text.trim(),
          if (_base64Image != null) 'base64Image': _base64Image,
        }, SetOptions(merge: true));
        
        // Disattiva la modalità modifica dopo il salvataggio
        _isEditing = false;
        notifyListeners();
        
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Errore aggiornamento dati: $e");
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    // IMPORTANTE: imageQuality bassa per evitare stringhe enormi che bloccano Firestore (Max 1MB per documento)
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery, 
      imageQuality: 25, // Compressione aggressiva necessaria per Base64 in Firestore
      maxWidth: 600,    // Ridimensiona anche la larghezza
    );

    if (pickedFile != null) {
      _imageFile = File(pickedFile.path);
      notifyListeners();
    }
  }
}
