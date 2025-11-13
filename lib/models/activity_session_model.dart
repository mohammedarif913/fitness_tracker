import 'package:hive/hive.dart';
import 'activity_model.dart';
import 'place_model.dart';

part 'activity_session_model.g.dart';

// ========== SESSION D'ACTIVITÉ ==========
// Représente une période continue d'un même type d'activité
@HiveType(typeId: 5)
class ActivitySession {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final ActivityType activityType; // Type d'activité (course, marche, immobile)

  @HiveField(2)
  final DateTime startTime; // Début de la session

  @HiveField(3)
  final DateTime? endTime; // Fin de la session (null si en cours)

  @HiveField(4)
  final double distance; // Distance parcourue en km

  @HiveField(5)
  final List<LocationPoint> routePoints; // Points GPS de la session

  @HiveField(6)
  final String? placeId; // ID du lieu où se déroule la session (optionnel)

  @HiveField(7)
  final String? placeName; // Nom du lieu (ex: "Mon Gym", "Parc Central")

  ActivitySession({
    required this.id,
    required this.activityType,
    required this.startTime,
    this.endTime,
    this.distance = 0.0,
    required this.routePoints,
    this.placeId,
    this.placeName,
  });

  // Calculer la durée en secondes
  int getDuration() {
    if (endTime == null) {
      return DateTime.now().difference(startTime).inSeconds;
    }
    return endTime!.difference(startTime).inSeconds;
  }

  // Vérifier si la session est en cours
  bool isActive() {
    return endTime == null;
  }
}

// ========== STATISTIQUES JOURNALIÈRES ==========
@HiveType(typeId: 6)
class DailyStats {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final int totalStationarySeconds; // Temps total immobile

  @HiveField(2)
  final int totalWalkingSeconds; // Temps total marche

  @HiveField(3)
  final int totalRunningSeconds; // Temps total course

  @HiveField(4)
  final double totalDistance; // Distance totale en km

  @HiveField(5)
  final List<String> sessionIds; // IDs des sessions de la journée

  @HiveField(6)
  final Map<String, int> placesDuration; // Durée par lieu (placeId -> secondes)

  DailyStats({
    required this.date,
    this.totalStationarySeconds = 0,
    this.totalWalkingSeconds = 0,
    this.totalRunningSeconds = 0,
    this.totalDistance = 0.0,
    required this.sessionIds,
    required this.placesDuration,
  });

  // Temps total d'activité (tous types confondus)
  int getTotalActiveSeconds() {
    return totalStationarySeconds + totalWalkingSeconds + totalRunningSeconds;
  }

  // Obtenir le temps formaté pour un type d'activité
  String getFormattedDuration(ActivityType type) {
    int seconds;
    switch (type) {
      case ActivityType.stationary:
        seconds = totalStationarySeconds;
        break;
      case ActivityType.walking:
        seconds = totalWalkingSeconds;
        break;
      case ActivityType.running:
        seconds = totalRunningSeconds;
        break;
    }

    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${secs}s';
    } else if (minutes > 0) {
      return '${minutes}m ${secs}s';
    } else {
      return '${secs}s';
    }
  }
}
