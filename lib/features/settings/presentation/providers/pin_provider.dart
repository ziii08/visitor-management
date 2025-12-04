import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/pin_service.dart';

// PIN Service Provider
final pinServiceProvider = Provider((ref) => PinService());

// PIN State
class PinState {
  final bool isPinSet;
  final bool isAuthenticated;

  const PinState({
    this.isPinSet = false,
    this.isAuthenticated = false,
  });

  PinState copyWith({
    bool? isPinSet,
    bool? isAuthenticated,
  }) {
    return PinState(
      isPinSet: isPinSet ?? this.isPinSet,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

// PIN Notifier
class PinNotifier extends StateNotifier<PinState> {
  final PinService pinService;

  PinNotifier(this.pinService) : super(const PinState()) {
    _checkPinStatus();
  }

  Future<void> _checkPinStatus() async {
    final isPinSet = await pinService.isPinSet();
    state = state.copyWith(isPinSet: isPinSet);
  }

  Future<bool> setupPin(String pin) async {
    if (!pinService.isValidPinFormat(pin)) {
      return false;
    }

    await pinService.setupPin(pin);
    state = state.copyWith(isPinSet: true, isAuthenticated: true);
    return true;
  }

  Future<bool> verifyPin(String pin) async {
    final isCorrect = await pinService.verifyPin(pin);
    if (isCorrect) {
      state = state.copyWith(isAuthenticated: true);
    }
    return isCorrect;
  }

  Future<bool> changePin(String oldPin, String newPin) async {
    if (!pinService.isValidPinFormat(newPin)) {
      return false;
    }

    return await pinService.changePin(oldPin, newPin);
  }

  Future<void> resetPin() async {
    await pinService.resetPin();
    state = const PinState();
  }

  void logout() {
    state = state.copyWith(isAuthenticated: false);
  }

  Future<void> refresh() async {
    await _checkPinStatus();
  }
}

// PIN Provider
final pinProvider = StateNotifierProvider<PinNotifier, PinState>(
  (ref) {
    final pinService = ref.watch(pinServiceProvider);
    return PinNotifier(pinService);
  },
);
