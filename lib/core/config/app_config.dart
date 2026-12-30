import 'package:firebase_core/firebase_core.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/article_language.dart';
import '../firebase/firebase_options.dart';
import '../network/api_config.dart';

part 'app_config.g.dart';

/// The two builds of the app (`flutter run --flavor <name>`).
enum Flavor {
  /// Firebase emulators and the local Wikipedia stand-in
  /// (`tool/dev_wikipedia_server.dart`), all on the developer's computer.
  development,

  /// The real Firebase project and the real Wikipedia.
  production;

  /// The flavour the app was built with. [name] is Flutter's `appFlavor`,
  /// which is null when no `--flavor` was given (tests, iOS): that build
  /// is the production one, as before flavours existed.
  static Flavor fromName(String? name) =>
      name == 'development' ? Flavor.development : Flavor.production;
}

/// What differs between the two flavours. Everything else is the same.
class AppConfig {
  const AppConfig({required this.flavor, this.devHost = ''});

  final Flavor flavor;

  /// The developer's computer as the phone sees it, for the emulators and
  /// the Wikipedia stand-in. Empty means the default of the platform; see
  /// [devHostFor].
  final String devHost;

  static const production = AppConfig(flavor: Flavor.production);

  /// The port of `tool/dev_wikipedia_server.dart`.
  static const devWikipediaPort = 8090;

  /// The project id of the development build. Firebase treats an id that
  /// starts with `demo-` as emulator-only: it needs no registration and
  /// can never reach a real project.
  static const devProjectId = 'demo-wikidaily';

  bool get isDevelopment => flavor == Flavor.development;

  /// Whether Auth and Firestore go to the emulators.
  bool get usesFirebaseEmulators => isDevelopment;

  /// Where one Wikipedia edition is reached.
  String wikipediaUrl(ArticleLanguage language) => isDevelopment
      ? 'http://$devHost:$devWikipediaPort/${language.code}'
      : ApiConfig.wikipediaUrl(language);

  /// The address of the production AI server (`ai-worker/`, a Cloudflare
  /// Worker). Not a secret: the Gemini key stays on the server. A build
  /// can point elsewhere with `--dart-define=AI_WORKER_URL=https://...`,
  /// or use the offline stub with `--dart-define=AI_WORKER_URL=`.
  static const productionAiUrl = String.fromEnvironment(
    'AI_WORKER_URL',
    defaultValue: 'https://wikidaily-ai.wikidaily.workers.dev',
  );

  /// Where the AI tools send an article: the AI server in production, the
  /// local stand-in (`tool/dev_wikipedia_server.dart`, offline answers)
  /// in development. Empty means no AI server: the offline stub answers.
  String get aiUrl =>
      isDevelopment ? 'http://$devHost:$devWikipediaPort/ai' : productionAiUrl;

  /// The Firebase project of this flavour.
  FirebaseOptions get firebaseOptions => isDevelopment
      ? const FirebaseOptions(
          apiKey: 'demo-api-key',
          appId: '1:000000000000:android:0000000000000000',
          messagingSenderId: '000000000000',
          projectId: devProjectId,
        )
      : DefaultFirebaseOptions.currentPlatform;

  /// Where the developer's computer is reached from this device: [override]
  /// when one is given (a phone on the same Wi-Fi), otherwise 10.0.2.2 on
  /// Android (the Android emulator's name for the computer) and localhost
  /// elsewhere.
  static String devHostFor({required bool isAndroid, String override = ''}) {
    if (override.isNotEmpty) return override;
    return isAndroid ? '10.0.2.2' : 'localhost';
  }
}

/// The configuration of the running build. `main` replaces it with the one
/// of the flavour; tests keep the production default.
@Riverpod(keepAlive: true)
AppConfig appConfig(Ref ref) => AppConfig.production;
