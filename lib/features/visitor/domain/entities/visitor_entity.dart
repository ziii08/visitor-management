import 'package:equatable/equatable.dart';

/// Domain entity representing a visitor
/// 
/// This is the pure business logic representation,
/// independent of database or UI concerns
class VisitorEntity extends Equatable {
  final int? id;
  final DateTime visitDateTime;
  final String name;
  final String phoneNumber;
  final String? company;
  final String? meetingWith;
  final String? purpose;
  final String? plateNumber;
  final String? idType;
  final String? idNumber;
  final DateTime? createdAt;

  const VisitorEntity({
    this.id,
    required this.visitDateTime,
    required this.name,
    required this.phoneNumber,
    this.company,
    this.meetingWith,
    this.purpose,
    this.plateNumber,
    this.idType,
    this.idNumber,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        visitDateTime,
        name,
        phoneNumber,
        company,
        meetingWith,
        purpose,
        plateNumber,
        idType,
        idNumber,
        createdAt,
      ];

  /// Create a copy with modified fields
  VisitorEntity copyWith({
    int? id,
    DateTime? visitDateTime,
    String? name,
    String? phoneNumber,
    String? company,
    String? meetingWith,
    String? purpose,
    String? plateNumber,
    String? idType,
    String? idNumber,
    DateTime? createdAt,
  }) {
    return VisitorEntity(
      id: id ?? this.id,
      visitDateTime: visitDateTime ?? this.visitDateTime,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      company: company ?? this.company,
      meetingWith: meetingWith ?? this.meetingWith,
      purpose: purpose ?? this.purpose,
      plateNumber: plateNumber ?? this.plateNumber,
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Check if visitor has complete information
  bool get isComplete {
    return name.isNotEmpty && phoneNumber.isNotEmpty;
  }

  /// Get display text for the visitor (for lists)
  String get displayText => '$name - $phoneNumber';
}
