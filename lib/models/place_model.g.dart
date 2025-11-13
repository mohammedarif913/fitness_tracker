// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PlaceAdapter extends TypeAdapter<Place> {
  @override
  final int typeId = 3;

  @override
  Place read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Place(
      id: fields[0] as String,
      name: fields[1] as String,
      type: fields[2] as PlaceType,
      latitude: fields[3] as double,
      longitude: fields[4] as double,
      radius: fields[5] as double,
      isUserDefined: fields[6] as bool,
      address: fields[7] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Place obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.latitude)
      ..writeByte(4)
      ..write(obj.longitude)
      ..writeByte(5)
      ..write(obj.radius)
      ..writeByte(6)
      ..write(obj.isUserDefined)
      ..writeByte(7)
      ..write(obj.address);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PlaceTypeAdapter extends TypeAdapter<PlaceType> {
  @override
  final int typeId = 4;

  @override
  PlaceType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return PlaceType.home;
      case 1:
        return PlaceType.work;
      case 2:
        return PlaceType.gym;
      case 3:
        return PlaceType.park;
      case 4:
        return PlaceType.restaurant;
      case 5:
        return PlaceType.shop;
      case 6:
        return PlaceType.school;
      case 7:
        return PlaceType.other;
      default:
        return PlaceType.home;
    }
  }

  @override
  void write(BinaryWriter writer, PlaceType obj) {
    switch (obj) {
      case PlaceType.home:
        writer.writeByte(0);
        break;
      case PlaceType.work:
        writer.writeByte(1);
        break;
      case PlaceType.gym:
        writer.writeByte(2);
        break;
      case PlaceType.park:
        writer.writeByte(3);
        break;
      case PlaceType.restaurant:
        writer.writeByte(4);
        break;
      case PlaceType.shop:
        writer.writeByte(5);
        break;
      case PlaceType.school:
        writer.writeByte(6);
        break;
      case PlaceType.other:
        writer.writeByte(7);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlaceTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
