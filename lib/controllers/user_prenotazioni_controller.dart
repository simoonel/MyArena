import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/prenotazione.dart';

class UserPrenotazioniController {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<List<Prenotazione>> caricaPrenotazioniUtente() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception("Utente non autenticato");
    }

    final snapshot = await _db
        .collection('users')
        .doc(user.uid)
        .collection('prenotazioni')
        .orderBy('start', descending: false)
        .get();

    return snapshot.docs
        .map((d) => Prenotazione.fromFirestore(d.data(), d.id))
        .toList();
  }

  /// 🔹 Future
  List<Prenotazione> future(List<Prenotazione> all) {
    final now = DateTime.now();
    return all.where((p) => p.start.isAfter(now)).toList();
  }

  /// 🔹 Passate
  List<Prenotazione> passate(List<Prenotazione> all) {
    final now = DateTime.now();
    return all.where((p) => p.end.isBefore(now)).toList();
  }

  Future<void> cancellaPrenotazione(Prenotazione p) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("Non autenticato");

    final batch = FirebaseFirestore.instance.batch();

    // ❌ rimuove da utente
    final userRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('prenotazioni')
        .doc(p.id);

    // ❌ rimuove da campo
    final campoRef = FirebaseFirestore.instance
        .collection('campi')
        .doc(p.campoId)
        .collection('prenotazioni')
        .doc(p.id);

    batch.delete(userRef);
    batch.delete(campoRef);

    await batch.commit();
  }
}
