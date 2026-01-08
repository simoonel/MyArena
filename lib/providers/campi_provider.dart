import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/campo.dart';
import 'package:flutter/foundation.dart';

class CampiProvider with ChangeNotifier {
  List<Campo> _campi = [];
  // List<Campo> _campi = [];
  String _filtro = "Tutti";
  String _searchQuery = "";

  double? latUtente;
  double? lonUtente;

  // 🔥 Getter intelligente che applica i filtri "al volo"
  List<Campo> get campi {
    // 1. Partiamo da tutti i campi
    List<Campo> risultati = _campi;

    // 2. Applichiamo Filtro Categoria
    if (_filtro != "Tutti") {
      String filtroBackend = _filtro == "Calcio a 5" ? "calcio_5" : _filtro;
      risultati = risultati.where((c) => c.tipologia.toLowerCase() == filtroBackend.toLowerCase()).toList();
    }

    // 3. Applichiamo Filtro Ricerca
    if (_searchQuery.isNotEmpty) {
      risultati = risultati.where((c) =>
        c.nome.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.citta.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        c.tipologia.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    return risultati;
  }
  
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
  /// 🔥 Imposta il filtro categoria
  void filtraCampi(String tipo) {
    _filtro = tipo;
    notifyListeners();
  }

  /// 🔥 Imposta la query di ricerca
  void cerca(String query) {
    _searchQuery = query;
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
