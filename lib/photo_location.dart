import 'package:geolocator/geolocator.dart';

class PhotoLocationService {
  /// Obține locația curentă sau `null` dacă nu se poate.
  Future<Position?> getCurrentPosition() async {
    // Verificăm dacă locația e pornită pe device
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print('Location service is disabled');
      return null;
    }

    // Verificăm permisiunea
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print('Location permission denied');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print('Location permission denied forever');
      return null;
    }

    // Dacă am ajuns aici, avem voie → luăm poziția
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    print('Poză făcută la: ${position.latitude}, ${position.longitude}');
    return position;
  }
}
