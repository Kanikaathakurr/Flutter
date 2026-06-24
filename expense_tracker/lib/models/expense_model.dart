import 'package:hive/hive.dart';

/// Data model representing a single expense record.
///
/// Extends [HiveObject] so individual instances retrieved from a Hive box
/// can call `.save()` and `.delete()` directly on themselves.
class ExpenseModel extends HiveObject {
  /// Unique identifier, also used as the Hive box key for this record.
  final String id;

  /// The monetary amount of the expense. Always > 0.
  double amount;

  /// One of the fixed expense categories (Food, Travel, Shopping, etc.).
  String category;

  /// Free-text description of the expense (e.g. "Lunch with team").
  String description;

  /// The date the expense occurred.
  DateTime date;

  ExpenseModel({
    required this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });
}

/// Manually written Hive [TypeAdapter] for [ExpenseModel].
///
/// Hive normally generates this class via `build_runner`, but it is written
/// by hand here so the project compiles with zero code-generation steps.
/// `typeId` must be unique across all Hive adapters registered in the app.
class ExpenseModelAdapter extends TypeAdapter<ExpenseModel> {
  @override
  final int typeId = 0;

  @override
  ExpenseModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExpenseModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      category: fields[2] as String,
      description: fields[3] as String,
      date: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ExpenseModel obj) {
    writer
      ..writeByte(5) // number of fields being written
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.category)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.date);
  }
}
