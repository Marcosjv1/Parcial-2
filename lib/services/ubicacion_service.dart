// geolocator es el paquete que lee el GPS del teléfono
import 'package:geolocator/geolocator.dart';

// GADGET 3: GPS
// SOLID (S): un servicio por gadget
class UbicacionService {
  // Position trae latitud, longitud, precisión, etc
  static Future<Position> obtenerUbicacion() async {
    // 1
    final gpsActivo = await Geolocator.isLocationServiceEnabled();
    if (!gpsActivo) {
      throw Exception('El GPS está desactivado');
    }

    // 2
    var permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission(); // lo volvemos a pedir
    }
    // Si aun así no lo dio, no podemos seguir
    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {
      throw Exception('No se dio permiso de ubicación');
    }

    // 3
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high, // la más precisa posible
        timeLimit: Duration(seconds: 15), // si tarda más, lanza error y no se queda
      ),
    );
  }
}
