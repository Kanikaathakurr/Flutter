import 'package:hive/hive.dart';

/// Data model representing a single income record.
///
/// Extends [HiveObject] so individual instances retrieved from a Hive box
/// can call `.save()` and `.delete()` directly on themselves.
class IncomeModel extends HiveObject {
  /// Unique identifier, also used as the Hive box key for this record.
  final String id;

  /// The monetary amount of the income. Always > 0.
  double amount;

  /// Where the income came from (e.g. "Salary", "Freelance").
  String source;

  /// The date the income was received.
  DateTime date;

  IncomeModel({
    required this.id,
    required this.amount,
    required this.source,
    required this.date,
  });
}

/// Manually written Hive [TypeAdapter] for [IncomeModel].
///
/// `typeId` must be unique across all adapters registered in the app.
/// ExpenseModelAdapter uses 0, so IncomeModelAdapter uses 1.
class IncomeModelAdapter extends TypeAdapter<IncomeModel> {
  @override
  final int typeId = 1;

  @override
  IncomeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IncomeModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      source: fields[2] as String,
      date: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, IncomeModel obj) {
    writer
      ..writeByte(4) // number of fields being written
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.source)
      ..writeByte(3)
      ..write(obj.date);
  }
}
