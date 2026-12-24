import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks favorite garden IDs across Explore Gardens and Garden Details.
class FavoriteGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {'garden-oakridge'};

  void toggle(String gardenId) {
    final next = Set<String>.from(state);
    if (!next.add(gardenId)) {
      next.remove(gardenId);
    }
    state = next;
  }

  bool isFavorite(String gardenId) => state.contains(gardenId);
}

final favoriteGardensProvider =
    NotifierProvider<FavoriteGardensNotifier, Set<String>>(
      FavoriteGardensNotifier.new,
    );

/// Tracks gardens the user has joined locally during this session.
class JoinedGardensNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String gardenId) {
    final next = Set<String>.from(state);
    if (!next.add(gardenId)) {
      next.remove(gardenId);
    }
    state = next;
  }
}

final joinedGardensProvider =
    NotifierProvider<JoinedGardensNotifier, Set<String>>(
      JoinedGardensNotifier.new,
    );
