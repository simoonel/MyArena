import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class GeoProvider with ChangeNotifier {
  double? latitudine;
  double? longitudine;
  String? nomePosizione; // Nome leggibile della posizione (es. "Milano, Italia")
  bool posizionePronta = false;
  String? erroreGPS;

  /// Metodo pubblico che ottiene la posizione GPS e aggiorna il provider
  Future<void> initLocation() async {
    try {
      erroreGPS = null;
      final pos = await _getUserLocation();
      latitudine = pos.latitude;
      longitudine = pos.longitude;
      posizionePronta = true;
      
      // Ottieni il nome della posizione
      await _aggiornaNomelocalita();
      
      print("✅ POSIZIONE OTTENUTA: $latitudine, $longitudine - $nomePosizione");
    } catch (e) {
      erroreGPS = e.toString();
      posizionePronta = false;
      print("❌ ERRORE GPS: $e");
    }
    notifyListeners();
  }

  /// Imposta manualmente la posizione cercando un indirizzo
  Future<bool> cercaIndirizzo(String indirizzo) async {
    try {
      erroreGPS = null;
      List<Location> locations = await locationFromAddress(indirizzo);
      
      if (locations.isEmpty) {
        erroreGPS = "Indirizzo non trovato";
        notifyListeners();
        return false;
      }

      latitudine = locations.first.latitude;
      longitudine = locations.first.longitude;
      posizionePronta = true;
      
      await _aggiornaNomelocalita();
      
      print("📍 Nuova posizione da indirizzo: $latitudine, $longitudine - $nomePosizione");
      notifyListeners();
      return true;
    } catch (e) {
      erroreGPS = "Errore ricerca: $e";
      print("❌ Errore ricerca indirizzo: $e");
      notifyListeners();
      return false;
    }
  }

  /// Usa GPS per tornare alla posizione reale
  Future<void> usaPosizioneGPS() async {
    await initLocation();
  }

  /// Reverse geocoding: converte coordinate in nome città
  Future<void> _aggiornaNomelocalita() async {
    if (latitudine == null || longitudine == null) return;
    
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitudine!,
        longitudine!,
      );
      
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        // Costruisci un nome leggibile
        List<String> parti = [];
        if (p.locality?.isNotEmpty == true) parti.add(p.locality!);
        if (p.administrativeArea?.isNotEmpty == true && p.administrativeArea != p.locality) {
          parti.add(p.administrativeArea!);
        }
        if (p.country?.isNotEmpty == true) parti.add(p.country!);
        
        nomePosizione = parti.join(", ");
        if (nomePosizione?.isEmpty == true) {
          nomePosizione = "${latitudine!.toStringAsFixed(4)}, ${longitudine!.toStringAsFixed(4)}";
        }
      }
    } catch (e) {
      // Fallback alle coordinate
      nomePosizione = "${latitudine!.toStringAsFixed(4)}, ${longitudine!.toStringAsFixed(4)}";
      print("⚠️ Reverse geocoding fallito: $e");
    }
  }

  /// Funzione privata che richiede permessi + ottiene posizione GPS
  Future<Position> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("GPS disattivato. Attivalo dalle impostazioni.");
    }

    LocationPermission permission = await Geolocator.checkPermission();
    print("📍 Stato permesso attuale: $permission");
    
    if (permission == LocationPermission.denied) {
      print("📍 Richiedo permesso localizzazione...");
      permission = await Geolocator.requestPermission();
      print("📍 Risultato richiesta: $permission");
      
      if (permission == LocationPermission.denied) {
        throw Exception("Permesso localizzazione negato dall'utente.");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception(
        "Permesso localizzazione negato permanentemente. "
        "Vai in Impostazioni > Privacy > Localizzazione per abilitarlo."
      );
    }

    print("📍 Ottenendo posizione GPS...");
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
