import 'dart:math';

class FareCalculator {
  static const double minFare        = 50.0;   // PKR
  static const double ratePerKm      = 15.0;   // PKR per km

  /// Haversine formula — straight-line distance between two GPS points
  static double distanceKm(
      double lat1, double lon1,
      double lat2, double lon2,
      ) {
    const r = 6371.0; // Earth radius km
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(lat1)) * cos(_rad(lat2)) *
            sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  /// Charge the SELLER: rider's location → restaurant
  static double sellerCharge(double riderLat, double riderLon,
      double restLat,  double restLon) {
    final dist = distanceKm(riderLat, riderLon, restLat, restLon);
    return _calculate(dist);
  }

  /// Charge the CUSTOMER: restaurant → customer's location
  static double customerCharge(double restLat, double restLon,
      double custLat, double custLon) {
    final dist = distanceKm(restLat, restLon, custLat, custLon);
    return _calculate(dist);
  }

  static double _calculate(double distKm) {
    final fare = distKm * ratePerKm;
    return fare < minFare ? minFare : double.parse(fare.toStringAsFixed(2));
  }

  static double _rad(double deg) => deg * pi / 180;
}