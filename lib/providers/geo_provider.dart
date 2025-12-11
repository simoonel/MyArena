import 'package:flutter/cupertino.dart';
import 'package:geolocator/geolocator.dart';

class GeoProvider with ChangeNotifier {
  double? latitudine;
  double? longitudine;
  bool posizionePronta = false;

  //Metodo pubblico che ottiene la posizione e aggiorna il provider
  Future<void> initLocation() async {
    final pos = await _getUserLocation();
    latitudine = pos.latitude;
    longitudine = pos.longitude;
    posizionePronta = true;
    notifyListeners();
    print("POSIZIONE: $latitudine - $longitudine");

  }

  //Funzione privata che richiede permessi + ottiene posizione
  Future<Position> _getUserLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception("Attiva il GPS");
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception("Permessi negati");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception("Permessi negati in modo permanente");
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }
}
