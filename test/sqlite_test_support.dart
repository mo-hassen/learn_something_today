import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart';

/// The drift tests run SQLite on the computer that runs `flutter test`,
/// not on a phone, so the computer needs the SQLite library. (From the
/// course week 8 lab.)
///
/// - Windows: the sqlite3 package uses `sqlite3.dll` when one is on the
///   PATH, and otherwise `winsqlite3.dll`, which comes with Windows 10 and
///   11. Nothing to install in the usual case.
/// - macOS: the SQLite that comes with macOS is used.
/// - Linux: `libsqlite3.so` only exists with the development package
///   (libsqlite3-dev), so this falls back to the runtime library name.
void configureSqliteForTests() {
  if (!Platform.isLinux) return;
  open.overrideFor(OperatingSystem.linux, () {
    try {
      return DynamicLibrary.open('libsqlite3.so');
    } on ArgumentError {
      return DynamicLibrary.open('libsqlite3.so.0');
    }
  });
}
