import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/campo.dart';
import 'package:flutter/foundation.dart';

class CampiProvider with ChangeNotifier {
  List<Campo> _campi = [];
  List<Campo> _campiFiltrati = [];
  String _filtro = "Tutti";

  List<Campo> get campi => _filtro == "Tutti" ? _campi : _campiFiltrati;
  String get filtro => _filtro;

  /// 🔥 Carica campi da Firestore
  Future<void> fetchCampi() async {
    final snapshot = await FirebaseFirestore.instance.collection('campi').get();

    _campi = snapshot.docs
        .map((doc) => Campo.fromFirestore(doc.data(), doc.id))
        .toList();

    notifyListeners();
  }

  /// 🔥 Filtra i campi per tipologia
  void filtraCampi(String tipo) {
    _filtro = tipo;

    if (_filtro == "Tutti") {
      _campiFiltrati = [];
    } else {
      _campiFiltrati = _campi.where((campo) => campo.tipologia == tipo).toList();
    }

    notifyListeners();
  }

  void cerca(String query) {
  if (query.isEmpty) {
    filtraCampi(filtro); // reimposta il filtro originale
  } else {
    _campi = _campi.where((campo) =>
        campo.nome.toLowerCase().contains(query.toLowerCase()) ||
        campo.citta.toLowerCase().contains(query.toLowerCase()) ||
        campo.tipologia.toLowerCase().contains(query.toLowerCase())
    ).toList();
  }
  notifyListeners();
}

}
