import 'package:drift/drift.dart';

@DataClassName('VisitorData')
class Visitors extends Table {
  // Primary key
  IntColumn get id => integer().autoIncrement()();

  // Visit information - required
  DateTimeColumn get visitDateTime => dateTime()();
  
  // Required visitor information
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get phoneNumber => text().withLength(min: 8, max: 20)();
  
  // Optional visitor information
  TextColumn get company => text().withLength(max: 100).nullable()();
  TextColumn get meetingWith => text().withLength(max: 100).nullable()();
  TextColumn get purpose => text().withLength(max: 500).nullable()();
  
  // Vehicle information
  TextColumn get plateNumber => text().withLength(max: 20).nullable()();
  
  // Identity document
  TextColumn get idType => text().withLength(max: 20).nullable()();
  TextColumn get idNumber => text().withLength(max: 50).nullable()();
  
  // Metadata
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
