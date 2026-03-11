import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/api_client.dart';
import '../data/pin_repository.dart';
import '../models/pin_model.dart';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class PinState {
  final List<PinModel> pins;
  final bool isLoading;
  final String? error;

  const PinState({
    this.pins = const [],
    this.isLoading = false,
    this.error,
  });

  PinState copyWith({
    List<PinModel>? pins,
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return PinState(
      pins: pins ?? this.pins,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

class PinNotifier extends StateNotifier<PinState> {
  final PinRepository _repository;

  PinNotifier(this._repository) : super(const PinState());

  // ---- Fetch ---------------------------------------------------------------

  Future<void> fetchPins(String siteVisitId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final pins = await _repository.getPinsBySiteVisit(siteVisitId);
      state = state.copyWith(pins: pins, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // ---- Create --------------------------------------------------------------

  Future<PinModel?> createPin({
    required double x,
    required double y,
    double angle = 0,
    required String title,
    required String trade,
    required String observationType,
    String status = 'Open',
    String? assignedTo,
    String? notes,
    required String siteVisitId,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      final pin = await _repository.createPin(
        x: x,
        y: y,
        angle: angle,
        title: title,
        trade: trade,
        observationType: observationType,
        status: status,
        assignedTo: assignedTo,
        notes: notes,
        siteVisitId: siteVisitId,
      );
      // Append to local list immediately.
      state = state.copyWith(pins: [...state.pins, pin]);
      return pin;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return null;
    }
  }

  // ---- Update --------------------------------------------------------------

  Future<bool> updatePin(
    String id, {
    double? x,
    double? y,
    double? angle,
    String? title,
    String? trade,
    String? observationType,
    String? status,
    String? assignedTo,
    String? notes,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      final updated = await _repository.updatePin(
        id,
        x: x,
        y: y,
        angle: angle,
        title: title,
        trade: trade,
        observationType: observationType,
        status: status,
        assignedTo: assignedTo,
        notes: notes,
      );
      // Replace the matching pin in the list.
      final updatedList = state.pins.map((p) => p.id == id ? updated : p).toList();
      state = state.copyWith(pins: updatedList);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // ---- Delete --------------------------------------------------------------

  Future<bool> deletePin(String id) async {
    state = state.copyWith(clearError: true);
    try {
      await _repository.deletePin(id);
      // Remove from local list immediately.
      final updatedList = state.pins.where((p) => p.id != id).toList();
      state = state.copyWith(pins: updatedList);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // ---- Helpers -------------------------------------------------------------

  void clearError() => state = state.copyWith(clearError: true);
}

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final pinRepositoryProvider = Provider<PinRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return PinRepository(apiClient);
});

final pinProvider = StateNotifierProvider<PinNotifier, PinState>((ref) {
  final repository = ref.watch(pinRepositoryProvider);
  return PinNotifier(repository);
});
