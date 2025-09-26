import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';

class LocationController extends GetxController {
  var location = RxnString(); // Nullable observable string

  void setLocation(String loc) {
    location.value = loc;
  }

  void clearLocation() {
    location.value = null;
  }
  Future<bool> fetchLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        location.value = null;
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          location.value = null;
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        location.value = null;
        return false;
      }

      Position position = await Geolocator.getCurrentPosition();
      // You can do reverse geocoding here to get address string if needed
      location.value = "Lat: ${position.latitude.toStringAsFixed(4)}, Lng: ${position.longitude.toStringAsFixed(4)}";
      return true;
    } catch (e) {
      location.value = null;
      return false;
    }
  }
}
