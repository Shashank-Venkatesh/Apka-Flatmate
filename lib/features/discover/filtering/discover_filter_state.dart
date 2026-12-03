import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'discover_filters.dart';

class DiscoverFilterState {
  const DiscoverFilterState({
    required this.applied,
    required this.draft,
    this.isEditing = false,
  });

  final DiscoverFilters applied;
  final DiscoverFilters draft;
  final bool isEditing;

  DiscoverFilterState copyWith({
    DiscoverFilters? applied,
    DiscoverFilters? draft,
    bool? isEditing,
  }) {
    return DiscoverFilterState(
      applied: applied ?? this.applied,
      draft: draft ?? this.draft,
      isEditing: isEditing ?? this.isEditing,
    );
  }
}

class DiscoverFilterController extends Notifier<DiscoverFilterState> {
  @override
  DiscoverFilterState build() {
    final initial = DiscoverFilters();
    return DiscoverFilterState(applied: initial, draft: initial);
  }

  void beginDraft() {
    if (!state.isEditing) {
      state = state.copyWith(draft: state.applied, isEditing: true);
    }
  }

  void updateDraft(DiscoverFilters draft) {
    state = state.copyWith(draft: draft, isEditing: true);
  }

  void applyDraft() {
    state = DiscoverFilterState(
      applied: state.draft,
      draft: state.draft,
    );
  }

  void cancelDraft() {
    state = state.copyWith(draft: state.applied, isEditing: false);
  }

  void clearApplied() {
    final cleared = DiscoverFilters();
    state = DiscoverFilterState(applied: cleared, draft: cleared);
  }
}

final discoverFilterControllerProvider =
    NotifierProvider<DiscoverFilterController, DiscoverFilterState>(
      DiscoverFilterController.new,
    );
