// The stories of integration_test/stories.dart, run by `flutter test` on
// the computer (and so in CI): the drift database is a file in a temporary
// folder, so a restart opens the same data again, as on a phone.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learn_something_today/core/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../integration_test/stories.dart';
import '../sqlite_test_support.dart';

void main() {
  setUpAll(configureSqliteForTests);

  defineStories(() async {
    final folder = Directory.systemTemp.createTempSync('wikidaily_story_');
    addTearDown(() {
      // A story that failed may still hold the file open; Windows then
      // refuses, and the temporary folder is left for the system.
      try {
        folder.deleteSync(recursive: true);
      } on FileSystemException {
        // Nothing to do.
      }
    });
    final file = File('${folder.path}/app.sqlite');
    SharedPreferences.setMockInitialValues({});
    return StoryApp(
      openDatabase: () => AppDatabase(NativeDatabase(file)),
      prefs: await SharedPreferences.getInstance(),
    );
  });
}
