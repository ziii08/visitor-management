// Database constants
class DbConstants {
  // Database name
  static const String databaseName = 'visitors.db';
  static const int databaseVersion = 1;

  // Table names
  static const String visitorsTable = 'visitors';

  // Column names
  static const String columnId = 'id';
  static const String columnVisitDateTime = 'visit_date_time';
  static const String columnName = 'name';
  static const String columnPhoneNumber = 'phone_number';
  static const String columnCompany = 'company';
  static const String columnMeetingWith = 'meeting_with';
  static const String columnPurpose = 'purpose';
  static const String columnPlateNumber = 'plate_number';
  static const String columnIdType = 'id_type';
  static const String columnIdNumber = 'id_number';
  static const String columnCreatedAt = 'created_at';

  // ID Types
  static const List<String> idTypes = ['KTP', 'SIM', 'Paspor', 'Lainnya'];
}
