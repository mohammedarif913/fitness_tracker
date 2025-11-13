import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:hive/hive.dart';
import '../models/place_model.dart';
import '../models/activity_model.dart' as models;

class PlaceService {
  static const String _placesBoxName = 'places';
  Box<Place>? _placesBox;

  // ========== INITIALISER HIVE POUR LES LIEUX ==========
  Future<void> init() async {
    _placesBox = await Hive.openBox<Place>(_placesBoxName);
  }

  // ========== AJOUTER UN LIEU PRÉDÉFINI PAR L'UTILISATEUR ==========
  Future<void> addUserPlace({
    required String name,
    required PlaceType type,
    required double latitude,
    required double longitude,
    double radius = 100,
  }) async {
    if (_placesBox == null) await init();

    // Obtenir l'adresse via geocoding
    String? address;
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        address = '${placemark.street}, ${placemark.locality}, ${placemark.country}';
      }
    } catch (e) {
      print('Erreur geocoding: $e');
    }

    final place = Place(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      type: type,
      latitude: latitude,
      longitude: longitude,
      radius: radius,
      isUserDefined: true,
      address: address,
    );

    await _placesBox!.put(place.id, place);
  }

  // ========== SUPPRIMER UN LIEU ==========
  Future<void> deletePlace(String placeId) async {
    if (_placesBox == null) await init();
    await _placesBox!.delete(placeId);
  }

  // ========== OBTENIR TOUS LES LIEUX PRÉDÉFINIS ==========
  List<Place> getAllUserPlaces() {
    if (_placesBox == null) return [];
    return _placesBox!.values
        .where((place) => place.isUserDefined)
        .toList();
  }

  // ========== DÉTECTER LE LIEU ACTUEL (PRÉDÉFINI) ==========
  Place? detectUserDefinedPlace(models.LocationPoint currentLocation) {
    final userPlaces = getAllUserPlaces();

    for (var place in userPlaces) {
      double distance = Geolocator.distanceBetween(
        currentLocation.latitude,
        currentLocation.longitude,
        place.latitude,
        place.longitude,
      );

      // Si on est dans le rayon du lieu
      if (distance <= place.radius) {
        return place;
      }
    }

    return null; // Aucun lieu trouvé
  }

  // ========== DÉTECTER LE LIEU ACTUEL (AUTO VIA GEOCODING) ==========
  Future<Place?> detectPlaceAutomatically(models.LocationPoint currentLocation) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        currentLocation.latitude,
        currentLocation.longitude,
      );

      if (placemarks.isEmpty) return null;

      final placemark = placemarks.first;

      // Détecter le type de lieu basé sur les informations
      PlaceType type = _detectPlaceTypeFromPlacemark(placemark);

      // Créer un nom descriptif
      String name = placemark.name ?? placemark.street ?? 'Lieu inconnu';
      String address = '${placemark.street ?? ''}, ${placemark.locality ?? ''}, ${placemark.country ?? ''}';

      // Vérifier si ce lieu existe déjà dans la base
      final existingPlace = _findExistingAutoPlace(
        currentLocation.latitude,
        currentLocation.longitude,
      );

      if (existingPlace != null) {
        return existingPlace;
      }

      // Créer un nouveau lieu auto-détecté
      final place = Place(
        id: 'auto_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        type: type,
        latitude: currentLocation.latitude,
        longitude: currentLocation.longitude,
        radius: 100,
        isUserDefined: false,
        address: address,
      );

      // Sauvegarder temporairement (optionnel)
      if (_placesBox != null) {
        await _placesBox!.put(place.id, place);
      }

      return place;
    } catch (e) {
      print('Erreur détection automatique: $e');
      return null;
    }
  }

  // ========== DÉTECTER LE LIEU ACTUEL (COMBINÉ) ==========
  Future<Place?> detectCurrentPlace(models.LocationPoint currentLocation) async {
    // 1. Vérifier d'abord les lieux prédéfinis (priorité)
    Place? userPlace = detectUserDefinedPlace(currentLocation);
    if (userPlace != null) {
      return userPlace;
    }

    // 2. Sinon, détecter automatiquement
    return await detectPlaceAutomatically(currentLocation);
  }

  // ========== HELPER: DÉTECTER TYPE DE LIEU ==========
  PlaceType _detectPlaceTypeFromPlacemark(Placemark placemark) {
    final name = (placemark.name ?? '').toLowerCase();
    final street = (placemark.street ?? '').toLowerCase();

    if (name.contains('gym') || name.contains('fitness') ||
        street.contains('gym') || street.contains('fitness')) {
      return PlaceType.gym;
    } else if (name.contains('park') || name.contains('parc') ||
               street.contains('park') || street.contains('parc')) {
      return PlaceType.park;
    } else if (name.contains('restaurant') || name.contains('café') ||
               name.contains('coffee')) {
      return PlaceType.restaurant;
    } else if (name.contains('shop') || name.contains('store') ||
               name.contains('magasin')) {
      return PlaceType.shop;
    } else if (name.contains('school') || name.contains('university') ||
               name.contains('école') || name.contains('université')) {
      return PlaceType.school;
    }

    return PlaceType.other;
  }

  // ========== HELPER: TROUVER LIEU AUTO EXISTANT ==========
  Place? _findExistingAutoPlace(double latitude, double longitude) {
    if (_placesBox == null) return null;

    for (var place in _placesBox!.values) {
      if (!place.isUserDefined) {
        double distance = Geolocator.distanceBetween(
          latitude,
          longitude,
          place.latitude,
          place.longitude,
        );

        if (distance <= 50) {
          // Même lieu si < 50 mètres
          return place;
        }
      }
    }

    return null;
  }

  // ========== METTRE À JOUR UN LIEU ==========
  Future<void> updatePlace(String placeId, {
    String? name,
    PlaceType? type,
    double? radius,
  }) async {
    if (_placesBox == null) await init();

    final place = _placesBox!.get(placeId);
    if (place == null) return;

    final updatedPlace = Place(
      id: place.id,
      name: name ?? place.name,
      type: type ?? place.type,
      latitude: place.latitude,
      longitude: place.longitude,
      radius: radius ?? place.radius,
      isUserDefined: place.isUserDefined,
      address: place.address,
    );

    await _placesBox!.put(placeId, updatedPlace);
  }
}
