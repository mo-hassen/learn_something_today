import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/device/location_service.dart';
import '../../articles/data/articles_providers.dart';
import '../domain/nearby_place.dart';
import 'nearby_repository.dart';

part 'nearby_notifier.g.dart';

/// The articles near the reader.
///
/// `AsyncData(null)` means nothing was asked yet: the location is only
/// asked for when the reader taps the button, never when the screen opens
/// (asking in context, as in the course week 11 lecture). An error is a
/// [LocationException] (one per permission outcome) or an AppException
/// from Wikipedia.
@riverpod
class NearbyArticles extends _$NearbyArticles {
  @override
  Future<List<NearbyPlace>?> build() async => null;

  Future<void> find() async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    state = await AsyncValue.guard<List<NearbyPlace>?>(() async {
      final position = await ref
          .read(locationServiceProvider)
          .currentPosition();
      final language = ref.read(preferredLanguageProvider);
      return ref.read(nearbyRepositoryProvider).nearby(position, language);
    });
  }
}
