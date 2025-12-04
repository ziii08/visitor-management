// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Buku Tamu Digital';
  static const String appVersion = '1.0.0';

  // Pagination
  static const int defaultPageSize = 50;
  static const int maxPageSize = 100;

  // Validation
  static const int minPhoneLength = 10;
  static const int maxPhoneLength = 15;
  static const int minNameLength = 2;
  static const int maxNameLength = 100;

  // Backup
  static const String backupFolderName = 'VisitorBackup';
  static const int maxBackupAgeDays = 30;

  // Date Formats
  static const String dateFormat = 'dd-MM-yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd-MM-yyyy HH:mm';
  static const String backupDateFormat = 'yyyy-MM-dd-HH-mm';
}
