// The main user stories on a phone or emulator, with the real drift
// database file and the real shared_preferences store:
//
//   flutter test integration_test/stories_test.dart -d <device id>
//
// It clears WikiDaily's saved articles, favourites and settings on the
// test device first. The stories are in stories.dart.
import 'package:integration_test/integration_test.dart';
import 'package:learn_something_today/core/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'stories.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  defineStories(
    () async => StoryApp(
      openDatabase: AppDatabase.open,
      prefs: await SharedPreferences.getInstance(),
    ),
  );
}
