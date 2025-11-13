import 'package:hive/hive.dart';

part 'place_model.g.dart';

// ========== MODÈLE DE LIEU ==========
@HiveType(typeId: 3)
class Place {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name; // Nom du lieu (ex: "Mon Gym", "Parc Central")

  @HiveField(2)
  final PlaceType type; // Type de lieu

  @HiveField(3)
  final double latitude;

  @HiveField(4)
  final double longitude;

  @HiveField(5)
  final double radius; // Rayon en mètres pour détecter si on est dans ce lieu

  @HiveField(6)
  final bool isUserDefined; // true = lieu défini par utilisateur, false = détecté auto

  @HiveField(7)
  final String? address; // Adresse complète (optionnel)

  Place({
    required this.id,
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    this.radius = 100, // Par défaut 100 mètres
    required this.isUserDefined,
    this.address,
  });
}

// ========== TYPES DE LIEUX ==========
@HiveType(typeId: 4)
enum PlaceType {
  @HiveField(0)
  home, // Maison

  @HiveField(1)
  work, // Travail

  @HiveField(2)
  gym, // Gym

  @HiveField(3)
  park, // Parc

  @HiveField(4)
  restaurant, // Restaurant

  @HiveField(5)
  shop, // Magasin

  @HiveField(6)
  school, // École

  @HiveField(7)
  other, // Autre
}
