import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/favourite.dart';
import 'favourites_repository.dart';

/// The favourites of a signed-in reader: the copy on the phone ([local],
/// drift) and the copy in their account ([remote], Firestore).
///
/// The phone's copy is always read and written first, so saving works
/// offline and the list opens at once. Firestore is brought up to date
/// after it:
///
/// - **add / remove** go to the phone, then to Firestore without waiting.
///   Firestore queues the write while offline and sends it later; waiting
///   for it would freeze the bookmark button without a connection.
/// - **loadAll** reads both copies and merges them:
///   - a favourite only in Firestore (saved on another device) is copied
///     to the phone;
///   - a favourite saved on this phone as a guest is added to the account;
///   - a favourite of this account that is no longer in Firestore was
///     removed on another device, so it is removed here too;
///   - when both have the article, the later save wins.
///
/// When Firestore cannot be reached, the phone's copy is returned as it is.
class SyncedFavouritesRepository implements FavouritesRepository {
  SyncedFavouritesRepository({
    required this.local,
    required this.remote,
    required this.uid,
  });

  final FavouritesRepository local;
  final FavouritesRepository remote;

  /// The signed-in reader whose account [remote] belongs to.
  final String uid;

  @override
  Future<List<Favourite>> loadAll() async {
    final onPhone = await local.loadAll();
    final List<Favourite> inAccount;
    try {
      inAccount = await remote.loadAll();
    } on Exception catch (e) {
      _log('Favourites not synced: $e');
      return _newestFirst(onPhone);
    }

    final remoteById = {for (final f in inAccount) f.articleId: f};
    final merged = <String, Favourite>{};

    for (final mine in onPhone) {
      final theirs = remoteById[mine.articleId];
      if (theirs == null) {
        if (mine.userId == uid) {
          // Synced before, gone from the account: removed elsewhere.
          await local.remove(mine.articleId);
        } else {
          // Saved as a guest (or by another account): add it to this one.
          final adopted = mine.copyWith(userId: uid);
          await local.add(adopted);
          _send(remote.add(adopted));
          merged[mine.articleId] = adopted;
        }
      } else if (mine.savedAt.isAfter(theirs.savedAt)) {
        final updated = mine.copyWith(userId: uid);
        merged[mine.articleId] = updated;
        _send(remote.add(updated));
      } else {
        merged[mine.articleId] = theirs;
        if (theirs != mine) await local.add(theirs);
      }
    }

    for (final theirs in inAccount) {
      if (merged.containsKey(theirs.articleId)) continue;
      // Saved on another device.
      await local.add(theirs);
      merged[theirs.articleId] = theirs;
    }

    return _newestFirst(merged.values);
  }

  @override
  Future<void> add(Favourite favourite) async {
    final mine = favourite.copyWith(userId: uid);
    await local.add(mine);
    _send(remote.add(mine));
  }

  @override
  Future<void> remove(String articleId) async {
    await local.remove(articleId);
    _send(remote.remove(articleId));
  }

  /// Before the account is deleted: from Firestore first (that needs the
  /// account), then from the phone. A failure stops before the phone's
  /// copy is touched.
  @override
  Future<void> removeOwnedBy(String uid) async {
    await remote.removeOwnedBy(uid);
    await local.removeOwnedBy(uid);
  }

  /// Lets a Firestore write finish in the background. A failure is
  /// logged; the next [loadAll] tries again.
  void _send(Future<void> write) {
    unawaited(write.catchError((Object e) => _log('Favourite not synced: $e')));
  }

  /// Writes [message] to the console in debug builds only; a release
  /// build keeps the reader's activity out of the phone's log.
  static void _log(String message) {
    if (kDebugMode) debugPrint(message);
  }

  static List<Favourite> _newestFirst(Iterable<Favourite> favourites) {
    final sorted = [...favourites]
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return List.unmodifiable(sorted);
  }
}
