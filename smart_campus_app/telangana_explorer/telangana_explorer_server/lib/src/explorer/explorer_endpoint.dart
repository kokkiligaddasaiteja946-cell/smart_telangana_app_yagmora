import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Manages authenticated user profiles and favourite destinations in Postgres.
class ExplorerEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  String _requireUserId(Session session) {
    final userId = session.authenticated?.userIdentifier;
    if (userId == null || userId.isEmpty) {
      throw Exception('Authentication required.');
    }
    return userId;
  }

  Future<UserProfile> getProfile(Session session) async {
    final userId = _requireUserId(session);
    final existing = await UserProfile.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId),
    );
    if (existing != null) return existing;

    return UserProfile.db.insertRow(
      session,
      UserProfile(
        userId: userId,
        displayName: 'Explorer',
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<UserProfile> updateDisplayName(
    Session session,
    String displayName,
  ) async {
    final userId = _requireUserId(session);
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Display name cannot be empty.');
    }

    final existing = await UserProfile.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId),
    );
    if (existing != null) {
      return UserProfile.db.updateRow(
        session,
        existing.copyWith(
          displayName: trimmed,
          updatedAt: DateTime.now(),
        ),
      );
    }

    return UserProfile.db.insertRow(
      session,
      UserProfile(
        userId: userId,
        displayName: trimmed,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<List<FavouritePlace>> listFavourites(Session session) async {
    final userId = _requireUserId(session);
    return FavouritePlace.db.find(
      session,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.savedAt.desc(),
    );
  }

  Future<FavouritePlace> addFavourite(
    Session session,
    String placeName,
  ) async {
    final userId = _requireUserId(session);
    final trimmed = placeName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Place name cannot be empty.');
    }

    final existing = await FavouritePlace.db.findFirstRow(
      session,
      where: (t) => t.userId.equals(userId) & t.placeName.equals(trimmed),
    );
    if (existing != null) return existing;

    return FavouritePlace.db.insertRow(
      session,
      FavouritePlace(
        userId: userId,
        placeName: trimmed,
        savedAt: DateTime.now(),
      ),
    );
  }

  Future<bool> removeFavourite(Session session, String placeName) async {
    final userId = _requireUserId(session);
    final deleted = await FavouritePlace.db.deleteWhere(
      session,
      where: (t) =>
          t.userId.equals(userId) & t.placeName.equals(placeName.trim()),
    );
    return deleted.isNotEmpty;
  }
}
