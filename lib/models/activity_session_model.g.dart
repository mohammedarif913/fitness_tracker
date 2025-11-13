// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'activity_session_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ActivitySessionAdapter extends TypeAdapter<ActivitySession> {
  @override
  final int typeId = 5;

  @override
  ActivitySession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ActivitySession(
      id: fields[0] as String,
      activityType: fields[1] as ActivityType,
      startTime: fields[2] as DateTime,
      endTime: fields[3] as DateTime?,
      distance: fields[4] as double,
      routePoints: (fields[5] as List).cast<LocationPoint>(),
      placeId: fields[6] as String?,
      placeName: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, ActivitySession obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.activityType)
      ..writeByte(2)
      ..write(obj.startTime)
      ..writeByte(3)
      ..write(obj.endTime)
      ..writeByte(4)
      ..write(obj.distance)
      ..writeByte(5)
      ..write(obj.routePoints)
      ..writeByte(6)
      ..write(obj.placeId)
      ..writeByte(7)
      ..write(obj.placeName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ActivitySessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class DailyStatsAdapter extends TypeAdapter<DailyStats> {
  @override
  final int typeId = 6;

  @override
  DailyStats read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyStats(
      date: fields[0] as DateTime,
      totalStationarySeconds: fields[1] as int,
      totalWalkingSeconds: fields[2] as int,
      totalRunningSeconds: fields[3] as int,
      totalDistance: fields[4] as double,
      sessionIds: (fields[5] as List).cast<String>(),
      placesDuration: (fields[6] as Map).cast<String, int>(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyStats obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.totalStationarySeconds)
      ..writeByte(2)
      ..write(obj.totalWalkingSeconds)
      ..writeByte(3)
      ..write(obj.totalRunningSeconds)
      ..writeByte(4)
      ..write(obj.totalDistance)
      ..writeByte(5)
      ..write(obj.sessionIds)
      ..writeByte(6)
      ..write(obj.placesDuration);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyStatsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
