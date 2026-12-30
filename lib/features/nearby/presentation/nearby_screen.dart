import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/device/location_service.dart';
import '../../../core/presentation/state_views.dart';
import '../../../core/router/routes.dart';
import '../../articles/data/articles_providers.dart';
import '../../articles/presentation/widgets/fallback_notice.dart';
import '../data/nearby_notifier.dart';
import '../domain/nearby_place.dart';

/// "Articles near me": Wikipedia articles about places around the reader.
///
/// The location is asked for only when the reader taps the button. Each
/// way of not getting a position has its own message and the action that
/// helps: switch location on, ask again, or open the app settings.
class NearbyScreen extends ConsumerWidget {
  const NearbyScreen({super.key});

  static const fallbackMessage =
      'Amharic Wikipedia has no articles about places near you. '
      'Showing the English ones.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nearby = ref.watch(nearbyArticlesProvider);
    final find = ref.read(nearbyArticlesProvider.notifier).find;
    return Scaffold(
      appBar: AppBar(title: const Text('Articles near me')),
      body: nearby.when(
        loading: () => const _Message(
          leading: LoadingView(),
          text: 'Finding articles near you…',
        ),
        error: (error, _) => switch (error) {
          LocationException() => _LocationProblem(error: error, onRetry: find),
          _ => ErrorView(error: error, onRetry: find),
        },
        data: (places) => switch (places) {
          null => _Intro(onFind: find),
          [] => _Message(
            leading: const Icon(Icons.wrong_location_outlined, size: 48),
            text: 'No Wikipedia articles about places within 10 km of you.',
            actions: [
              OutlinedButton(
                onPressed: find,
                child: const Text('Search again'),
              ),
            ],
          ),
          final places => _PlaceList(places: places),
        },
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.onFind});

  final VoidCallback onFind;

  @override
  Widget build(BuildContext context) {
    return _Message(
      leading: const Icon(Icons.near_me_outlined, size: 48),
      text:
          'Find Wikipedia articles about the places around you.\n\n'
          'WikiDaily asks for your approximate location, sends it to '
          'Wikipedia rounded to about 1 km, and does not keep it.',
      actions: [
        FilledButton.icon(
          onPressed: onFind,
          icon: const Icon(Icons.my_location),
          label: const Text('Find articles near me'),
        ),
      ],
    );
  }
}

/// One message and one action for each [LocationException].
class _LocationProblem extends ConsumerWidget {
  const _LocationProblem({required this.error, required this.onRetry});

  final LocationException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.read(locationServiceProvider);
    final tryAgain = OutlinedButton(
      onPressed: onRetry,
      child: const Text('Try again'),
    );
    final (icon, hint, actions) = switch (error) {
      LocationServiceOffException() => (
        Icons.location_off_outlined,
        'Switch location on, then try again.',
        [
          FilledButton(
            onPressed: service.openLocationSettings,
            child: const Text('Open location settings'),
          ),
          tryAgain,
        ],
      ),
      LocationDeniedException() => (
        Icons.location_disabled_outlined,
        'Tap Try again and choose Allow. The rest of WikiDaily works '
            'without your location.',
        [FilledButton(onPressed: onRetry, child: const Text('Try again'))],
      ),
      LocationBlockedException() => (
        Icons.block,
        'Allow location for WikiDaily in the app settings, then try again.',
        [
          FilledButton(
            onPressed: service.openAppSettings,
            child: const Text('Open app settings'),
          ),
          tryAgain,
        ],
      ),
      LocationTimeoutException() => (
        Icons.timer_off_outlined,
        'Go near a window or outdoors, and try again.',
        [FilledButton(onPressed: onRetry, child: const Text('Try again'))],
      ),
    };
    return _Message(
      leading: Icon(icon, size: 48),
      text: '${error.message}\n$hint',
      actions: actions,
    );
  }
}

class _PlaceList extends ConsumerWidget {
  const _PlaceList({required this.places});

  final List<NearbyPlace> places;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(preferredLanguageProvider);
    final inAnotherLanguage = places.any((p) => p.language != language);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (inAnotherLanguage) ...[
          const FallbackNotice(message: NearbyScreen.fallbackMessage),
          const SizedBox(height: 8),
        ],
        for (final place in places)
          Card(
            child: ListTile(
              leading: const Icon(Icons.place_outlined),
              title: Text(place.title),
              subtitle: Text('${place.distanceLabel} away'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(
                Routes.articleFor(
                  place.articleId,
                  ref.read(preferredLanguageProvider),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// An icon or indicator, a text and some buttons in the middle of the
/// screen; scrolls when the space is short.
class _Message extends StatelessWidget {
  const _Message({
    required this.leading,
    required this.text,
    this.actions = const [],
  });

  final Widget leading;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading,
            const SizedBox(height: 16),
            Text(text, textAlign: TextAlign.center),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
