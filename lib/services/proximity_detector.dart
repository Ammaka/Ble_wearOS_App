/// Determines proximity of a sensor modul using RSSI and hysteresis.
class ProximityDetector {
  static const int openingThreshold = -40;
  static const int closingThreshold = -70;

  bool isNear(int rssi) {
    return rssi >= openingThreshold;
  }

  bool isFar(int rssi) {
    return rssi <= closingThreshold;
  }
}