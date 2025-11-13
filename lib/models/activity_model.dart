import 'package:hive/hive.dart';

part 'activity_model.g.dart';

// ========== MODEL PRINCIPAL ==========
@HiveType(typeId: 0)
class ActivityModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final ActivityType type;

  @HiveField(2)
  final DateTime startTime;

  @HiveField(3)
  final DateTime? endTime;

  @HiveField(4)
  final double distance;  // km

  @HiveField(5)
  final int duration;  // secondes

  @HiveField(6)
  final List<LocationPoint> route;

  ActivityModel({
    required this.id,
    required this.type,
    required this.startTime,
    this.endTime,
    required this.distance,
    required this.duration,
    required this.route,
  });
}

extension ActivityModelExtension on ActivityModel {
  ActivityModel copyWith({
    String? id,
    ActivityType? type,
    DateTime? startTime,
    DateTime? endTime,
    double? distance,
    int? duration,
    List<LocationPoint>? route,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      type: type ?? this.type,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      distance: distance ?? this.distance,
      duration: duration ?? this.duration,
      route: route ?? this.route,
    );
  }
}

// ========== ENUM (Course, Marche ou Immobile) ==========
@HiveType(typeId: 1)
enum ActivityType {
  @HiveField(0)
  running,   // Course

  @HiveField(1)
  walking,   // Marche

  @HiveField(2)
  stationary,   // Immobile
}

// ========== POINT GPS ==========
@HiveType(typeId: 2)
class LocationPoint {
  @HiveField(0)
  final double latitude;

  @HiveField(1)
  final double longitude;

  @HiveField(2)
  final DateTime timestamp;

  LocationPoint({
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}