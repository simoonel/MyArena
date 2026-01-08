import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SearchBarCustom extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const SearchBarCustom({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    // ---------------- IOS (RIMASTO UGUALE) ----------------
    if (Platform.isIOS) {
      return CupertinoSearchTextField(
        autofocus: true,
        controller: controller,
        onChanged: onChanged,
        placeholder: "Cerca campi...",
        padding: const EdgeInsets.all(12),
        backgroundColor: CupertinoColors.systemGrey5,
      );
    }

    // ---------------- ANDROID (CORRETTO) ----------------
    // Usiamo una Card o Material per avere sfondo solido e ombra
    return Material(
      elevation: 6, // Aggiunge l'ombra per staccarlo dallo sfondo
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(14),
      color: Colors.white, // SFONDO BIANCO SOLIDO (fondamentale per coprire la lista)
      child: TextField(
        autofocus: true,
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          hintText: "Cerca campi...",
          hintStyle: TextStyle(color: Colors.grey[600]),
          prefixIcon: const Icon(Icons.search, color: Colors.grey),
          
          // Lo sfondo interno del campo di testo
          filled: true,
          fillColor: Colors.grey[100], // Grigio chiarissimo ma SOLIDO, non trasparente
          
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          
          // Rimuoviamo i bordi neri di default, gestiamo tutto col raggio del Material
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.blue, width: 1.5), // Bordo colorato quando scrivi
          ),
        ),
      ),
    );
  }
}