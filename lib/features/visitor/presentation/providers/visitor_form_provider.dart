import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/visitor_entity.dart';
import '../../domain/repositories/visitor_repository.dart';
import 'providers.dart';

// Form state
class VisitorFormState {
  final DateTime visitDateTime;
  final String name;
  final String phoneNumber;
  final String company;
  final String meetingWith;
  final String purpose;
  final String plateNumber;
  final String idType;
  final String idNumber;
  final bool isSubmitting;
  final String? errorMessage;

  VisitorFormState({
    required this.visitDateTime,
    this.name = '',
    this.phoneNumber = '',
    this.company = '',
    this.meetingWith = '',
    this.purpose = '',
    this.plateNumber = '',
    this.idType = 'KTP',
    this.idNumber = '',
    this.isSubmitting = false,
    this.errorMessage,
  });

  VisitorFormState copyWith({
    DateTime? visitDateTime,
    String? name,
    String? phoneNumber,
    String? company,
    String? meetingWith,
    String? purpose,
    String? plateNumber,
    String? idType,
    String? idNumber,
    bool? isSubmitting,
    String? errorMessage,
  }) {
    return VisitorFormState(
      visitDateTime: visitDateTime ?? this.visitDateTime,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      company: company ?? this.company,
      meetingWith: meetingWith ?? this.meetingWith,
      purpose: purpose ?? this.purpose,
      plateNumber: plateNumber ?? this.plateNumber,
      idType: idType ?? this.idType,
      idNumber: idNumber ?? this.idNumber,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage,
    );
  }
}

// Form notifier
class VisitorFormNotifier extends StateNotifier<VisitorFormState> {
  final VisitorRepository repository;

  VisitorFormNotifier(this.repository)
      : super(VisitorFormState(visitDateTime: DateTime.now()));

  void updateName(String value) {
    state = state.copyWith(name: value, errorMessage: null);
  }

  void updatePhoneNumber(String value) {
    state = state.copyWith(phoneNumber: value, errorMessage: null);
  }

  void updateCompany(String value) {
    state = state.copyWith(company: value);
  }

  void updateMeetingWith(String value) {
    state = state.copyWith(meetingWith: value);
  }

  void updatePurpose(String value) {
    state = state.copyWith(purpose: value);
  }

  void updatePlateNumber(String value) {
    state = state.copyWith(plateNumber: value.toUpperCase());
  }

  void updateIdType(String value) {
    state = state.copyWith(idType: value);
  }

  void updateIdNumber(String value) {
    state = state.copyWith(idNumber: value);
  }

  void prefillFromVisitor(VisitorEntity visitor) {
    state = state.copyWith(
      name: visitor.name,
      phoneNumber: visitor.phoneNumber,
      company: visitor.company ?? '',
      meetingWith: visitor.meetingWith ?? '',
      plateNumber: visitor.plateNumber ?? '',
      idType: visitor.idType ?? 'KTP',
      idNumber: visitor.idNumber ?? '',
    );
  }

  void reset() {
    state = VisitorFormState(visitDateTime: DateTime.now());
  }

  Future<bool> submitForm() async {
    // Validation
    if (state.name.trim().isEmpty) {
      state = state.copyWith(errorMessage: 'Nama wajib diisi');
      return false;
    }

    if (state.phoneNumber.trim().isEmpty || state.phoneNumber.length < 10) {
      state = state.copyWith(
        errorMessage: 'Nomor HP wajib diisi (minimal 10 digit)',
      );
      return false;
    }

    state = state.copyWith(isSubmitting: true, errorMessage: null);

    try {
      final visitor = VisitorEntity(
        visitDateTime: state.visitDateTime,
        name: state.name.trim(),
        phoneNumber: state.phoneNumber.trim(),
        company: state.company.trim().isEmpty ? null : state.company.trim(),
        meetingWith: state.meetingWith.trim().isEmpty 
            ? null 
            : state.meetingWith.trim(),
        purpose: state.purpose.trim().isEmpty ? null : state.purpose.trim(),
        plateNumber: state.plateNumber.trim().isEmpty 
            ? null 
            : state.plateNumber.trim().toUpperCase(),
        idType: state.idType,
        idNumber: state.idNumber.trim().isEmpty 
            ? null 
            : state.idNumber.trim(),
      );

      await repository.insertVisitor(visitor);
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal menyimpan data: $e',
      );
      return false;
    }
  }
}

// Provider
final visitorFormProvider =
    StateNotifierProvider.autoDispose<VisitorFormNotifier, VisitorFormState>(
  (ref) {
    final repository = ref.watch(visitorRepositoryProvider);
    return VisitorFormNotifier(repository);
  },
);
