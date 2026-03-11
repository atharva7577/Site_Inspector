import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/api_client.dart';
import '../data/site_visit_repository.dart';
import '../models/site_visit_model.dart';

// ---------------------------------------------------------------------------
// State
// ---------------------------------------------------------------------------

class SiteVisitState {
  final bool isLoading;
  final String? error;
  final List<SiteVisitModel> visits;

  const SiteVisitState({
    this.isLoading = false,
    this.error,
    this.visits = const [],
  });

  SiteVisitState copyWith({
    bool? isLoading,
    String? error,
    List<SiteVisitModel>? visits,
  }) {
    return SiteVisitState(
      isLoading: isLoading ?? this.isLoading,
      error: error,                // null clears current error
      visits: visits ?? this.visits,
    );
  }
}

// ---------------------------------------------------------------------------
// Provider
// ---------------------------------------------------------------------------

final siteVisitProvider =
    StateNotifierProvider<SiteVisitNotifier, SiteVisitState>(
  (ref) => SiteVisitNotifier(
    SiteVisitRepository(ref.read(apiClientProvider)),
  ),
);

// ---------------------------------------------------------------------------
// Notifier
// ---------------------------------------------------------------------------

class SiteVisitNotifier extends StateNotifier<SiteVisitState> {
  final SiteVisitRepository _repo;

  SiteVisitNotifier(this._repo) : super(const SiteVisitState());

  // ── Fetch ────────────────────────────────────────────────────────────────

  Future<void> fetchByProject(String projectId) async {
    state = state.copyWith(isLoading: true);
    try {
      final visits = await _repo.getSiteVisitsByProject(projectId);
      state = state.copyWith(isLoading: false, visits: visits);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  // ── Create ───────────────────────────────────────────────────────────────

  Future<SiteVisitModel?> createVisit({
    required String projectId,
    required String title,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      final visit =
          await _repo.createSiteVisit(projectId: projectId, title: title);
      // Prepend so newest appears at top
      state = state.copyWith(
        isLoading: false,
        visits: [visit, ...state.visits],
      );
      return visit;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }

  // ── Delete ───────────────────────────────────────────────────────────────

  Future<bool> deleteVisit(String id) async {
    try {
      await _repo.deleteSiteVisit(id);
      state = state.copyWith(
        visits: state.visits.where((v) => v.id != id).toList(),
      );
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  // ── Utilities ─────────────────────────────────────────────────────────────

  void clearError() => state = state.copyWith(error: null);
}
