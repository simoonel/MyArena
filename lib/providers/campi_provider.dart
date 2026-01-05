import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/campo.dart';
import 'package:flutter/foundation.dart';

class CampiProvider with ChangeNotifier {
  List<Campo> _campi = [];
  List<Campo> _campiFiltrati = [];
  String _filtro = "Tutti";

  double? latUtente;
  double? lonUtente;

  List<Campo> get campi => _filtro == "Tutti" ? _campi : _campiFiltrati;
  String get filtro => _filtro;

  /// 🔥 Carica campi da Firestore
  Future<void> fetchCampi() async {
    print("--- INIZIO FETCH CAMPI ---");
    try {
      // 1. Controlliamo se scarica i documenti grezzi
      final snapshot = await FirebaseFirestore.instance.collection('campi').get();
      
      print("CONNESSIONE RIUSCITA. Documenti trovati: ${snapshot.docs.length}");

      if (snapshot.docs.isEmpty) {
        print("ATTENZIONE: La collezione 'campi' è vuota o non esiste!");
        print("Controlla su Firebase se la collezione si chiama esattamente 'campi' (minuscolo).");
      }

      final List<Campo> listaTemporanea = [];

      // 2. Proviamo a convertire uno per uno per trovare l'intruso
      for (var doc in snapshot.docs) {
        try {
          print("Analisi documento: ${doc.id}");
          print("Dati grezzi: ${doc.data()}"); // Vediamo cosa c'è dentro
          
          final campo = Campo.fromFirestore(doc.data(), doc.id);
          listaTemporanea.add(campo);
          print("✅ Conversione OK per ${doc.id}");
          
        } catch (e) {
          print("❌ ERRORE FATALE nel documento ${doc.id}:");
          print("Il motivo è: $e"); 
          // Se leggi "type 'String' is not a subtype of type 'double'", 
          // significa che Prezzo o Latitudine sono salvati come Stringa su Firebase ma il codice vuole un Numero.
        }
      }

      _campi = listaTemporanea;
      _ordinaCampiPerDistanza();
      notifyListeners();
      print("--- FINE FETCH CAMPI (Caricati: ${_campi.length}) ---");

    } catch (e) {
      print("❌ ERRORE GENERALE DI CONNESSIONE: $e");
      print("Controlla le Regole di Sicurezza di Firestore.");
    }
  }

  /// 🔥 Filtra i campi per tipologia
  void filtraCampi(String tipo) {
    _filtro = tipo;
    String filtroBackend = tipo;
    if (tipo == "Calcio a 5") {
      filtroBackend = "calcio_5";
    }
    String tipoLower = filtroBackend.toLowerCase();
    // print("Filtro UI: $_filtro, Filtro Backend: $filtroBackend");

    if (_filtro == "Tutti") {
      _campiFiltrati = [];
    } else {
      _campiFiltrati = _campi
          .where((campo) => campo.tipologia == tipoLower)
          .toList();
    }

    notifyListeners();
  }

  void cerca(String query) {
    if (query.isEmpty) {
      filtraCampi(filtro); // reimposta il filtro originale
    } else {
      _campi = _campi
          .where(
            (campo) =>
                campo.nome.toLowerCase().contains(query.toLowerCase()) ||
                campo.citta.toLowerCase().contains(query.toLowerCase()) ||
                campo.tipologia.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  void aggiornaPosizione(double lat, double lon) {
    latUtente = lat;
    lonUtente = lon;
    _ordinaCampiPerDistanza();
  }

  void _ordinaCampiPerDistanza() {
    if (latUtente == null || lonUtente == null) return;

    _campi.sort((a, b) {
      final distA = a.distanzaDa(latUtente!, lonUtente!);
      final distB = b.distanzaDa(latUtente!, lonUtente!);
      return distA.compareTo(distB);
    });

    notifyListeners();
  }
}
