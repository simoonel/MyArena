import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class MatchmakingProvider extends ChangeNotifier {
  bool isOnline = false; //stato globale

  void toggleOnline() {
    isOnline = !isOnline;
    notifyListeners(); // avvisa la UI che deve aggiornarsi
  }

  //stream per vedere le mie disponibilità in real time
  Stream<QuerySnapshot> get myAvailabilities{
    final user=FirebaseAuth.instance.currentUser;

    if(user==null)return const Stream.empty();

    return FirebaseFirestore.instance
    .collection('disponibilita')
    .where('userId',isEqualTo: user.uid)
    .orderBy('data')
    .snapshots();
  }

  //aggiungi disponibilità
  Future<void> addDisponibilita({
    required DateTime data,
    required TimeOfDay oraInizio,
    required TimeOfDay oraFine,
    required String sport,
  }) async {
    final user=FirebaseAuth.instance.currentUser;
    if(user==null)return;

    await FirebaseFirestore.instance.collection('disponibilita').add({
      'userId': user.uid,
      'userEmail': user.email, //per mostrare chi è all'organizzatore
      'data': Timestamp.fromDate(data),
      'oraInizio': "${oraInizio.hour}:${oraInizio.minute.toString().padLeft(2,'0')}",
      'oraFine': "${oraFine.hour}:${oraFine.minute.toString().padLeft(2,'0')}",
      'sport': sport,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  //elimina disponibilità
  Future<void> deleteDisponibilita(String docId) async{
    await FirebaseFirestore.instance.collection('disponibilita').doc(docId).delete();
  }
}
