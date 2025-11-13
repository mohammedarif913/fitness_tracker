import 'dart:async';
import 'package:geolocator/geolocator.dart';
import '../models/activity_model.dart' as models;

class LocationService {
  StreamSubscription<Position>? _positionSub;

  // ========== DEMANDER PERMISSION ==========
  Future<bool> requestPermission() async {
    // Vérifier si GPS activé
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    // Vérifier permission
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  // ========== OBTENIR POSITION ACTUELLE ==========
  Future<Position> getCurrentPosition() async {
    final hasPermission = await requestPermission();
    
    if (!hasPermission) {
      throw Exception('Permission de localisation refusée.');
    }
    
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  // ========== SUIVRE POSITION EN TEMPS RÉEL ==========
  void startPositionStream(
    void Function(Position) onData, {
    LocationAccuracy accuracy = LocationAccuracy.best,
    int distanceFilter = 10,
    void Function(Object)? onError,
  }) {
    _positionSub = Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
      ),
    ).listen(
      onData,
      onError: onError ?? (e) {
        print('Erreur position stream: $e');
      },
    );
  }

  // ========== ARRÊTER LE SUIVI ==========
  void stopPositionStream() {
    _positionSub?.cancel();
    _positionSub = null;
  }

  // ========== CONVERTIR POSITION → LOCATIONPOINT ==========
  models.LocationPoint positionToLocationPoint(Position position) {
    return models.LocationPoint(
      latitude: position.latitude,
      longitude: position.longitude,
      timestamp: DateTime.now(),
    );
  }

  // ========== CALCULER DISTANCE TOTALE ==========
  double calculateTotalDistance(List<models.LocationPoint> points) {
    if (points.length < 2) return 0.0;
    
    double totalDistance = 0.0;
    
    for (int i = 0; i < points.length - 1; i++) {
      totalDistance += Geolocator.distanceBetween(
        points[i].latitude,
        points[i].longitude,
        points[i + 1].latitude,
        points[i + 1].longitude,
      );
    }
    
    return totalDistance / 1000;  // Convertir en km
  }

  // ========== CALCULER VITESSE MOYENNE ==========
  double calculateAverageSpeed(double distance, int duration) {
    if (duration == 0) return 0.0;
    
    double hours = duration / 3600;
    return distance / hours;  // km/h
  }

  // ========== DÉTECTER TYPE D'ACTIVITÉ ==========
  models.ActivityType detectActivityType(double avgSpeed) {
    if (avgSpeed < 1) {
      return models.ActivityType.stationary;  // < 1 km/h = Immobile
    } else if (avgSpeed < 6) {
      return models.ActivityType.walking;  // 1-6 km/h = Marche
    } else {
      return models.ActivityType.running;  // ≥ 6 km/h = Course
    }
  }
}