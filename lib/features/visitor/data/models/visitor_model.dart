import 'package:drift/drift.dart';

import '../../../../database/app_database.dart';
import '../../domain/entities/visitor_entity.dart';

/// Data model for visitor with database serialization
class VisitorModel extends VisitorEntity {
  const VisitorModel({
    super.id,
    required super.visitDateTime,
    required super.name,
    required super.phoneNumber,
    super.company,
    super.meetingWith,
    super.purpose,
    super.plateNumber,
    super.idType,
    super.idNumber,
    super.createdAt,
  });

  /// Create from Drift VisitorData
  factory VisitorModel.fromData(VisitorData data) {
    return VisitorModel(
      id: data.id,
      visitDateTime: data.visitDateTime,
      name: data.name,
      phoneNumber: data.phoneNumber,
      company: data.company,
      meetingWith: data.meetingWith,
      purpose: data.purpose,
      plateNumber: data.plateNumber,
      idType: data.idType,
      idNumber: data.idNumber,
      createdAt: data.createdAt,
    );
  }

  /// Create from VisitorEntity
  factory VisitorModel.fromEntity(VisitorEntity entity) {
    return VisitorModel(
      id: entity.id,
      visitDateTime: entity.visitDateTime,
      name: entity.name,
      phoneNumber: entity.phoneNumber,
      company: entity.company,
      meetingWith: entity.meetingWith,
      purpose: entity.purpose,
      plateNumber: entity.plateNumber,
      idType: entity.idType,
      idNumber: entity.idNumber,
      createdAt: entity.createdAt,
    );
  }

  /// Convert to Drift Companion for insert/update
  VisitorsCompanion toCompanion() {
    return VisitorsCompanion(
      id: id != null ? Value(id!) : const Value.absent(),
      visitDateTime: Value(visitDateTime),
      name: Value(name),
      phoneNumber: Value(phoneNumber),
      company: Value(company),
      meetingWith: Value(meetingWith),
      purpose: Value(purpose),
      plateNumber: Value(plateNumber),
      idType: Value(idType),
      idNumber: Value(idNumber),
      createdAt: createdAt != null ? Value(createdAt!) : const Value.absent(),
    );
  }

  /// Convert to VisitorData
  VisitorData toData() {
    return VisitorData(
      id: id ?? 0,
      visitDateTime: visitDateTime,
      name: name,
      phoneNumber: phoneNumber,
      company: company,
      meetingWith: meetingWith,
      purpose: purpose,
      plateNumber: plateNumber,
      idType: idType,
      idNumber: idNumber,
      createdAt: createdAt ?? DateTime.now(),
    );
  }
}
