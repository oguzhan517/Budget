// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_hive_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BudgetHiveModelAdapter extends TypeAdapter<BudgetHiveModel> {
  @override
  final int typeId = 0;

  @override
  BudgetHiveModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BudgetHiveModel(
      name: fields[1] as String,
      categories: fields[5] as String,
      date: fields[3] as DateTime,
      amount: fields[2] as double,
      id: fields[0] as String,
      isIncome: fields[4] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, BudgetHiveModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.isIncome)
      ..writeByte(5)
      ..write(obj.categories);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetHiveModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
