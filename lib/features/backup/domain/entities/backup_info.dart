

class BackupInfo {
  final String id;
  final String name;
  final int sizeBytes;
  final DateTime createdAt;
  final bool isLocal;

  BackupInfo({
    required this.id,
    required this.name,
    required this.sizeBytes,
    required this.createdAt,
    this.isLocal = false,
  });

  String get sizeFormatted {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
